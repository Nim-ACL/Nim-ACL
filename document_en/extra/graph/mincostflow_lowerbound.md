# Min-cost flow with lower bounds (legacy)

This legacy implementation depends on the old path `lib/graph/mincostflow_generalized`. That compatibility path is outside the tracked source tree. In a clean tree without it, importing `atcoder/extra/graph/mincostflow_lowerbound` fails.

For minimum cost under edge lower and upper bounds and prescribed vertex balances, use [minimum-cost B-flow](bflow.html). Initialize with `initBFlow`, add supplies, demands and bounded edges, then call `solve`. To request exactly F units of source-to-sink flow, add supply F at the source and demand F at the sink. If edges have no lower bounds and original costs are nonnegative, use [ACL MinCostFlow](../../mincostflow.html).

This reference preserves the old URL. Providing a compatibility path alone does not qualify the old operations or their complexity.

The related reference below may have different prerequisites or a different API. [standard min-cost flow](../../mincostflow.html)
