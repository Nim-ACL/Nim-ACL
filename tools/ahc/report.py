"""Self-contained aggregate report; raw traces stay in per-run directories."""
import html
from pathlib import Path
from urllib.parse import quote
from decimal import Decimal, InvalidOperation
from collections import defaultdict


def write_report(root, result):
    escape = lambda x: html.escape(str(x), quote=True)
    parts = ['<!doctype html><meta charset="utf-8"><title>AHC tuning</title>',
             '<style>body{font:16px system-ui;margin:2rem;max-width:100rem}table{border-collapse:collapse}td,th{padding:.4rem;border:1px solid #bbb;text-align:left}h2{margin-top:2rem}</style>',
             '<h1>AHC offline evaluation</h1>', '<p>Training uses paired mean ranks; holdout uses only baseline and the frozen winner. Observed trace gain is a prefix statistic, not full-run accuracy or CPU attribution.</p>']
    def table(title, headers, rows):
        parts.append('<h2>' + escape(title) + '</h2><table><tr>' + ''.join('<th>' + escape(v) + '</th>' for v in headers) + '</tr>')
        for row in rows:
            parts.append('<tr>' + ''.join('<td>' + escape(v) + '</td>' for v in row) + '</tr>')
        parts.append('</table>')
    table('Training ranks', ['Config', 'Parameters', 'Mean rank'], [(r['config'], r['parameters'], r['mean_rank']) for r in result['training']])
    table("Selection ranks", ["Config","Parameters","Mean rank"], [(r["config"], r["parameters"],r["mean_rank"]) for r in result.get("selection_rank",[])])
    parts.append("<p>Excluded training configs: " + escape(result["excluded"]) + " · shortlist: " + escape(result.get("shortlist", [])) + " · selection failed: " + escape(result.get("selection_failed", [])) + "</p>")
    holdout = result['holdout']
    table('Holdout', ['Block', 'Status', 'Baseline', 'Selected', 'Gain', 'Relative gain', 'Outcome'], [(p['block'], p['status'], p.get('baseline'), p.get('selected'), p.get('gain'), p.get('relative_gain'), p.get('outcome')) for p in holdout['pairs']])
    parts.append('<p>Wins / ties / losses / failed: ' + escape([holdout[k] for k in ('wins','ties','losses','failed')]) + '</p>')
    if "comparisons" in result:
        table("Batch paired comparison", ["Config","Wins","Ties","Losses","Failed","Relative gain distribution"], [(i,v["wins"],v["ties"],v["losses"],v["failed"],v["relative_gain_distribution"]) for i,v in result["comparisons"].items()])
    table("Case score distributions", ["Phase","Case","Config","Runs","Failed","Score distribution","Wall seconds distribution","CPU seconds distribution"], [(r["phase"],r["case"],r["config"],r["runs"],r["failed"],r["score"],r["wall_seconds"],r.get("cpu_seconds")) for r in result.get("distributions",[])])
    table('Runs', ['Phase','Block','Config','Status','Score','Score source','Wall seconds','Artifact'], [(r['phase'],r['block'],r['config'],r['status'],r.get('score'),r.get('score_source'),round(r.get('wall_seconds',0),4),r['artifact']) for r in result['runs']])
    table('Observed neighborhood efficiency', ['Run','Name','Observed prefix','Proposals','Accept rate','Gain samples','Gain / proposal','Gain / accepted'], [(r['artifact'],n['name'],r['trace']['observed_proposals'],n['proposals'],n['acceptance_rate'],n['gain_samples'],n['net_gain_per_proposal'],n['net_gain_per_accepted']) for r in result['runs'] if 'trace' in r for n in r['trace']['neighborhoods']])
    table("Exact stage profile (explicit caller stages)", ["Run","Stage","Neighborhood","Trials","Feasible rate","Accepted","Improving acceptance","Worsening acceptance","Net gain/trial","Best gain/trial","Wall samples","Wall gain/s","CPU samples","CPU gain/s"], [(r["artifact"],n["stage"],n["name"],n["trials"],n["feasible_rate"],n["accepted"],n["improving_acceptance_rate"],n["worsening_acceptance_rate"],n["net_gain_per_trial"],n["best_gain_per_trial"],n["wallSamples"],n["wall_sample_gain_per_second"],n["cpuSamples"],n["cpu_sample_gain_per_second"]) for r in result["runs"] if "profile" in r for n in r["profile"]["rows"]])
    # Aggregate paired ranks by named temperature axes. Other parameters are kept in the table above.
    rows = [r for r in result["training"] if "start" in r["parameters"] and "end" in r["parameters"]]
    if rows:
        starts = sorted({float(r["parameters"]["start"]) for r in rows}); ends = sorted({float(r["parameters"]["end"]) for r in rows}); cells = defaultdict(list)
        for r in rows: cells[float(r["parameters"]["start"]),float(r["parameters"]["end"])].append(float(r["mean_rank"]))
        peak = max(float(r["mean_rank"]) for r in rows) or 1
        parts.append("<h2>Temperature grid (mean training rank across other evaluated parameters)</h2><table><tr><th>Start / End</th>"+"".join(f"<th>{e:g}</th>" for e in ends)+"</tr>")
        for a in starts:
            parts.append(f"<tr><th>{a:g}</th>")
            for b in ends:
                values=cells[a,b]
                if not values: parts.append("<td>missing</td>");continue
                average=sum(values)/len(values);shade=round(95-50*average/peak)
                parts.append(f"<td style=\"background:hsl(140 45% {shade}%);color:#111\">{average:.3f} (n={len(values)})</td>")
            parts.append("</tr>")
        parts.append("</table>")
    parts.append(curve_panels(root,result))
    parts.append("<h2>Individual artifacts</h2><ul>")
    for r in result["runs"]:
        rel=r["artifact"]; artifact=root/rel; links=[]
        for name in ("result.json","input.txt","output.txt","annealing.trace.json","annealing.profile.json","trace.html"):
            if (artifact/name).is_file():links.append(f'<a href="{quote(rel+"/"+name)}">{name}</a>')
        parts.append("<li>"+escape(rel)+" · "+" · ".join(links)+"</li>")
    parts.append("</ul>")
    (root / 'report.html').write_text('\n'.join(parts), encoding='utf-8')




def curve_panels(root, result):
    """Group only identical observed step numbers, never align different cases."""
    import json
    from comparison import distribution, score_number
    grouped = defaultdict(list)
    for row in result['runs']:
        if row['status'] != 'ok': continue
        path = root / row['artifact'] / 'annealing.trace.json'
        if not path.is_file(): continue
        try:
            doc = json.loads(path.read_text())
            curve = {}
            for event in doc['events']:
                if event['kind'] == 'anneal/sample':
                    value = json.loads(event['after'])
                    curve[value['step']] = score_number(value['best'])
            if curve:
                grouped[row['phase'],row['block'].split('-seed',1)[0],row['config']].append(curve)
        except (KeyError, ValueError, TypeError, OSError, InvalidOperation): continue
    series=[]; panels=[]
    for (phase,case,config),curves in sorted(grouped.items()):
        common=sorted(set.intersection(*(set(c) for c in curves)))
        if not common: continue
        # Fixed cap for plotting only. Full raw run observations remain linked.
        steps = common if len(common)<=64 else [common[i*(len(common)-1)//63] for i in range(64)]
        points=[dict(step=step,**distribution([c[step] for c in curves])) for step in steps]
        series.append(dict(phase=phase,case=case,config=config,seed_count=len(curves),points=points))
        rows=[(p['step'],float(p['median']),float(p['p25']),float(p['p75'])) for p in points]
        import math
        if not all(math.isfinite(v) for row in rows for v in row[1:]):continue
        lo=min(row[2] for row in rows);hi=max(row[3] for row in rows)
        scale=max(abs(lo),abs(hi),1.0);span=hi/scale-lo/scale
        def point(step,value):
            x=20+600*(step-rows[0][0])/max(1,rows[-1][0]-rows[0][0]);y=90 if span==0 else 160-140*(value/scale-lo/scale)/span
            return f'{x:.2f},{y:.2f}'
        band=' '.join([point(row[0],row[2]) for row in rows]+[point(row[0],row[3]) for row in reversed(rows)])
        median=' '.join(point(row[0],row[1]) for row in rows)
        title=html.escape(f'{phase} / {case} / config {config} · {len(curves)} observed seeds')
        panels.append(f'<figure><figcaption>{title}</figcaption><svg viewBox="0 0 640 180" width="520" role="img" aria-label="median and interquartile band"><polygon points="{band}" fill="#86b7d8" opacity="0.5"/><polyline points="{median}" fill="none" stroke="#116b8a" stroke-width="2"/></svg><p>Observed steps {rows[0][0]}–{rows[-1][0]}; score range {lo:g}–{hi:g}.</p></figure>')
    (root/'curve-summary.json').write_text(json.dumps(series,ensure_ascii=False,indent=2)+'\n')
    return '<h2>Observed best-score curves</h2><p>Median and interquartile band at identical observed steps, per case/config. Missing steps are omitted. Graph coordinates are approximate; see curve-summary.json and individual traces.</p>'+''.join(panels) if panels else ''
