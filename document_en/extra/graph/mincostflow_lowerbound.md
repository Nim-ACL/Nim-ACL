# Min-cost flow with lower bounds (legacy)

Check feasibility under flow lower bounds. The tracked Generalized implementation is used, and repeated explicit builds reuse demand edges.

For minimum cost under edge lower and upper bounds and prescribed vertex balances, use [minimum-cost B-flow](bflow.html). Initialize with `initBFlow`, add supplies, demands and bounded edges, then call `solve`. To request exactly F units of source-to-sink flow, add supply F at the source and demand F at the sink. If edges have no lower bounds and original costs are nonnegative, use [ACL MinCostFlow](../../mincostflow.html).

The related reference below may have different prerequisites or a different API. [standard min-cost flow](../../mincostflow.html)

## Feasibility example

```nim
import atcoder/extra/graph/[mincostflow_lowerbound, mincostflow_generalized]
var f = initMinCostFlowLowerBound[int, int, GRAPHTYPE_POSITIVEEDGE](3)
f.add_edge(0, 1, 1, 1, 0)
f.add_edge(1, 2, 0, 1, 0)
f.build()
f.build()
doAssert f.can_flow(0, 2)
```

Run a cost-returning operation once on a fresh graph. A known counterexample combines a fixed unit of flow at cost 4 with a separate unit path costing 2+3. The current cost operation returns (2, 5) where (2, 9) is expected. Cost computation and the integer width of distances and potentials for variable edges retain existing issues. Keep input capacities and accumulated demand within the capacity type. Formal performance is unmeasured.

The two can_flow overloads test capacities and lower bounds using a temporary maximum-flow graph. They do not use edge costs or retain artificial edges after a query. The source-to-sink form checks for a nonnegative flow; callers must provide distinct valid original vertices. The cost-returning operations keep the existing cost solver and its width requirements.

The capacity-only maximum-flow calls are resolved by the concrete graph type. Normal imports, plain, embed and bundle use the same maximum-flow implementation.
