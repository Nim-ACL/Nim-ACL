# Maximum flow with lower bounds (experimental)

> The v0.5.3 build path produces diagnostic output. This can affect judges that require exact stdout.

This implementation handles source-to-sink maximum flow with lower and upper edge bounds.

## Minimal example

```nim
import std/options
import atcoder/extra/graph/maxflow_lowerbound

var g = initMaxFlowLowerBound[int](2)
g.add_edge(0, 1, 2, 5)
doAssert g.max_flow(0, 1).get == 5
```

## API and requirements

Initialize with `initMaxFlowLowerBound[Cap](n)` and add edges with `add_edge(u, v, low, high)`. Use zero-based vertices, no self-loops, and `0 <= low <= high`. Use a signed integer type because intermediate vertex balances can be negative, and keep intermediate quantities representable.

Use `max_flow(s, t)` once on a fresh graph after adding all edges. It checks feasibility and then runs a residual maximum-flow computation. Both operations mutate residual capacities. Calling `build` after all edges have been added is optional. Repeating it before the first solve leaves the demand edges unchanged. Do not call `can_flow` before `max_flow` or reuse a solved graph for another query. The auxiliary edge from sink to source has capacity `Cap.high div 10`; it must not restrict the required flow.

The reduction adds two vertices and O(V) edges and invokes [ACL MaxFlow](../../maxflow.html) up to twice. Use ACL MaxFlow directly if there are no lower bounds. For prescribed supplies and demands or costs, see [minimum-cost B-flow](bflow.html).

## Optional explicit construction

```nim
import std/options
import atcoder/extra/graph/maxflow_lowerbound

var capacityGraph = initMaxFlowLowerBound[int](3)
capacityGraph.add_edge(0, 1, 1, 4)
capacityGraph.add_edge(1, 2, 1, 4)
capacityGraph.build()
capacityGraph.build()
doAssert capacityGraph.max_flow(0, 2).get == 4
```
