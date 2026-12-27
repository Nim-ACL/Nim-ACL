"""Paired ranking and score statistics, preserving decimal score text."""
from decimal import Decimal, localcontext
import statistics


def score_number(value):
    if isinstance(value, (bool, list, dict)) or value is None:
        raise ValueError("score must be a finite number or numeric string")
    result = Decimal(str(value))
    if not result.is_finite():
        raise ValueError("non-finite score")
    return result


def rank_training(rows, parameters, blocks, direction, indices=None):
    expected = len(blocks)
    indices = list(range(len(parameters))) if indices is None else indices
    eligible = [i for i in indices if sum(r["config"] == i and r["status"] == "ok" for r in rows) == expected]
    rank = {i: Decimal(0) for i in eligible}
    for block, *_ in blocks:
        values = {r["config"]: score_number(r["score"]) for r in rows if r["block"] == block and r["config"] in eligible}
        for i, value in values.items():
            better = sum(v < value if direction == "minimize" else v > value for v in values.values())
            ties = sum(v == value for v in values.values())
            rank[i] += Decimal(better) + Decimal(ties - 1) / 2
    summary = [{"config": i, "parameters": parameters[i], "mean_rank": str(rank[i] / expected)} for i in sorted(eligible, key=lambda i: (rank[i], i))]
    return summary, [i for i in indices if i not in eligible]


def paired_summary(rows, winner, direction):
    pairs = []
    for block in sorted({r["block"] for r in rows}):
        group = {r["config"]: r for r in rows if r["block"] == block}
        a, b = group[0], group[winner]
        if a["status"] != "ok" or b["status"] != "ok":
            pairs.append({"block": block, "status": "failed"})
            continue
        base, selected = score_number(a["score"]), score_number(b["score"])
        gain = difference(base, selected) if direction == "minimize" else difference(selected, base)
        pairs.append({"block": block, "status": "ok", "baseline": str(base), "selected": str(selected),
                      "gain": str(gain), "relative_gain": str(gain / abs(base)) if base else None, "outcome": "win" if gain > 0 else "loss" if gain < 0 else "tie",
                      "baseline_seconds": a["wall_seconds"], "selected_seconds": b["wall_seconds"]})
    complete = [p for p in pairs if p["status"] == "ok"]
    gains = [score_number(p["gain"]) for p in complete]
    return {"pairs": pairs, "completed": len(complete), "failed": len(pairs) - len(complete),
            "wins": sum(g > 0 for g in gains), "ties": sum(g == 0 for g in gains), "losses": sum(g < 0 for g in gains),
            "gain_distribution": distribution(gains),
            "relative_gain_distribution": distribution([score_number(p["relative_gain"]) for p in complete if p["relative_gain"] is not None])}



def difference(a, b):
    with localcontext() as context:
        context.prec = max(50, max(a.adjusted(), b.adjusted()) - min(a.as_tuple().exponent, b.as_tuple().exponent) + 3)
        return a - b


def distribution(values):
    if not values:
        return None
    values = sorted(values)
    with localcontext() as context:
        context.prec = max(50, max(v.adjusted() for v in values) - min(v.as_tuple().exponent for v in values) + 6)
        def percentile(f):
            position = Decimal(len(values) - 1) * Decimal(f)
            low = int(position)
            high = min(low + 1, len(values) - 1)
            return values[low] + (values[high] - values[low]) * (position - low)
        return {"n": len(values), "mean": str(statistics.mean(values)), "median": str(statistics.median(values)),
                "min": str(values[0]), "max": str(values[-1]),
                "sample_sd": str(statistics.stdev(values)) if len(values) > 1 else None,
                "p10": str(percentile("0.10")), "p25": str(percentile("0.25")),
                "p75": str(percentile("0.75")), "p90": str(percentile("0.90"))}


def describe_runs(rows):
    """Separate distributions for each case/config/phase; failures stay counted."""
    groups = {}
    for row in rows:
        key = (row["phase"], row["block"].split("-seed", 1)[0], row["config"])
        groups.setdefault(key, []).append(row)
    result = []
    for (phase, case, config), group in sorted(groups.items()):
        good = [row for row in group if row["status"] == "ok"]
        result.append({"phase": phase, "case": case, "config": config, "runs": len(group),
                       "failed": len(group) - len(good),
                       "score": distribution([score_number(r["score"]) for r in good]),
                       "wall_seconds": distribution([Decimal(str(r["wall_seconds"])) for r in group if "wall_seconds" in r]),
                       "cpu_seconds": distribution([Decimal(str(r["cpu_seconds"])) for r in group if "cpu_seconds" in r])})
    return result
