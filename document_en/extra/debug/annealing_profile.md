# Annealing neighborhood profile

Wrap the search in `profileAnnealingFile(profile, names, stages, path)` and report already computed observations with `profileAnnealingMove(profile, stage, neighborhood, feasible, accepted, newBest, gain, bestGain)`. Both indices are zero-based. Positive gain means improvement in either optimization direction. Infeasible proposals have `feasible=false`, `accepted=false`, and `newBest=false`. Use `NaN` for unavailable gains.

Optional `wallNs` and `cpuNs` are measured nanoseconds; the default −1 means missing. The profiler reads no clock and consumes no random numbers. The caller defines which costs are included and may use deterministic sampling. Measured costs and gains refer to the same samples; there is no extrapolation.

Enable with `-d:naclAnnealingProfile`. The disabled implementation removes observation arguments and executes the original block. Memory is proportional to neighborhood count times stage count. The output is aggregated JSON, not a per-operation log. Float sums are approximate; unavailable and overflowed values are distinguishable. Histogram bins are `(-∞,-100),[-100,-10),[-10,0),{0},(0,10],(10,100],(100,1000],(1000,∞)`.

Use this independently or alongside `traceAnnealingFile`. Stage definitions are supplied by the caller. Local gain efficiency alone cannot establish which neighborhood is useful for the entire search.
