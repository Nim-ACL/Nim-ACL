"""Analyze bounded observations from the shared trace and optional profile."""
import json
import math
from decimal import Decimal


def trace_summary(path):
    """Read the last actually recorded cumulative sample, never extrapolate."""
    doc = json.loads(path.read_text())
    samples = [json.loads(e["after"]) for e in doc["events"] if e["kind"] == "anneal/sample"]
    if not samples:
        return {"observed_proposals": 0, "neighborhoods": []}
    last = samples[-1]
    rows = []
    for name, counts in last["neighborhoods"].items():
        n = counts["proposals"]
        covered = counts.get("gainSamples", 0)
        gain = counts.get("acceptedGain")
        usable = n > 0 and covered == n and gain is not None and not counts.get("gainOverflow")
        if usable and not math.isfinite(gain):
            usable = False
        rows.append({"name": name, "proposals": n, "accepted": counts["accepted"],
                     "improved": counts["improved"], "worsened": counts["worsened"],
                     "accepted_worse": counts["acceptedWorse"], "best_updates": counts["bestUpdates"],
                     "gain_samples": covered, "accepted_gain": gain if usable else None,
                     "acceptance_rate": counts["accepted"] / n if n else None,
                     "net_gain_per_proposal": gain / n if usable else None,
                     "net_gain_per_accepted": gain / counts["accepted"] if usable and counts["accepted"] else None})
    return {"observed_proposals": last["step"], "observed_elapsed_ms": last["elapsedMs"],
            "limit_reached": doc.get("limitReached", False), "omitted": doc.get("omitted", 0),
            "neighborhoods": rows}



def ratio(numerator, denominator):
    if not denominator: return None
    value = numerator / denominator
    return value if math.isfinite(value) else None


def rate_per_second(gain, nanoseconds):
    if not nanoseconds: return None
    # Scaling first in binary float can overflow even when the final rate is finite.
    value = float(Decimal(str(gain)) * Decimal(1000000000) / Decimal(str(nanoseconds)))
    return value if math.isfinite(value) else None


def profile_summary(path):
    doc = json.loads(path.read_text())
    if doc['schema'] != 1:
        raise ValueError('unsupported profile schema')
    rows = []
    for row in doc['rows']:
        c = row['counts']
        gain = c['netGain'] if c['gainSamples'] == c['feasible'] and not c['gainOverflow'] else None
        best = c['bestGain'] if c['bestGainSamples'] == c['bestUpdates'] and not c['bestGainOverflow'] else None
        result = {"stage": row['stage'], "name": row['name'], **c,
                  "rejected": c['trials'] - c['accepted'], "feasible_rate": ratio(c['feasible'], c['trials']),
                  "acceptance_rate": ratio(c['accepted'], c['trials']),
                  "improving_acceptance_rate": ratio(c['acceptedImproving'], c['improving']),
                  "worsening_acceptance_rate": ratio(c['acceptedWorsening'], c['worsening']),
                  "net_gain_per_trial": ratio(gain, c['trials']) if gain is not None else None,
                  "net_gain_per_accepted": ratio(gain, c['accepted']) if gain is not None else None,
                  "best_gain_per_trial": ratio(best, c['trials']) if best is not None else None,
                  "best_updates_per_trial": ratio(c['bestUpdates'], c['trials'])}
        for kind in ('wall', 'cpu'):
            measured = c[kind+'Ns']
            samples = c[kind+'Samples']
            result[kind+'_mean_ns'] = ratio(measured, samples) if not c[kind+'Overflow'] else None
            result[kind+'_sample_gain_per_second'] = (rate_per_second(c[kind+'SampleGain'], measured)
                if not c[kind+'Overflow'] and not c[kind+'GainOverflow'] and c[kind+'GainSamples']==samples else None)
        rows.append(result)
    return {"stages": doc['stages'], "rows": rows}


def temperature_estimate(losses, target):
    """Solve mean(exp(-loss/T))=target for positive worsening magnitudes."""
    if not losses or not all(math.isfinite(x) and x > 0 for x in losses) or not 0 < target < 1:
        raise ValueError('positive finite losses and target strictly between 0 and 1 required')
    # Use logarithmic bisection to cover wide-magnitude distributions.
    lower = math.log(min(losses)) - math.log(-math.log(target))
    upper = math.log(max(losses)) - math.log(-math.log(target))
    if upper > math.log(float.fromhex('0x1.fffffffffffffp+1023')):
        raise ValueError('estimated temperature exceeds float range')
    for _ in range(80):
        mid = (lower + upper) / 2
        rate = sum(math.exp(-math.exp(min(709.0, math.log(x)-mid))) for x in losses) / len(losses)
        if rate < target:
            lower = mid
        else:
            upper = mid
    answer = math.exp((lower + upper) / 2)
    if not math.isfinite(answer) or answer == 0:
        raise ValueError('estimated temperature outside float range')
    return answer
