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

The two can_flow overloads test capacities and lower bounds with a temporary maximum-flow graph. The endpoint form checks for a nonnegative flow between distinct original vertices. Feasibility uses no edge costs. The solver retains no auxiliary edges in the public graph.

## Maximum flow and cost curve

For each original edge e, supply bounds 0 ≤ l_e ≤ u_e and a unit cost c_e. A feasible solution has l_e ≤ f_e ≤ u_e and obeys conservation away from the endpoints. Its cost is the sum of c_e·f_e over original edges. If the flow internally uses additional amount x_e above the lower bound, f_e = l_e + x_e. Auxiliary edges have no role in this sum.

For distinct original vertices s and t, max_flow(s, t) returns Option[(Cap, Cost)]. It first maximizes the feasible nonnegative s-to-t flow and then reports the least cost for that amount. The slope(s, t) call returns Option[seq[(Cap, Cost)]] with the breakpoints from the smallest feasible nonnegative amount through the largest. Each point gives the minimum cost at its flow, and a segment gives the constant marginal cost between its endpoints. Both return none when infeasible.

A fixed unit on 0→2 costs 4. An additional unit can travel 0→1→2 at cost 2+3. The maximum therefore sends one unit on each original edge and costs 1·4 + 1·2 + 1·3 = 9. The fixed unit is also the first feasible point on the cost curve.

```nim
import atcoder/extra/graph/[mincostflow_lowerbound, mincostflow_generalized]
import std/options

var graph = initMinCostFlowLowerBound[int, int, GRAPHTYPE_POSITIVEEDGE](3)
graph.add_edge(0, 2, 1, 1, 4)
graph.add_edge(0, 1, 0, 1, 2)
graph.add_edge(1, 2, 0, 1, 3)

doAssert graph.can_flow(0, 2)
doAssert graph.max_flow(0, 2).get == (2, 9)
doAssert graph.slope(0, 2).get == @[(1, 4), (2, 9)]
```

The example checks the expected cost from the known edge flows. This wrapper returns the total flow and cost, or the curve, without exposing the individual edge flows. The repair includes fixed lower-bound charges and the cost of constructing the feasible flow. It retains valid residual potentials when optimizing further, so residual rearrangements contribute their signed cost changes.

Built-in signed integer capacities and costs use native arithmetic when a conservative preflight bound permits. The solver chooses the width before the cost phases update any residual state. On the wider route, path arithmetic uses Int128 and the objective uses Int256. This bound for path quantities is independent of the bound for the sum of original-edge products. Individual input capacities must fit Cap. Each returned cost must fit Cost. For the checked signed-integer path, a cost outside that range is reported as OverflowDefect. A max_flow call checks the endpoint it returns; slope checks its returned breakpoints.

Normal imports and the tested plain, embed and bundle profiles are supported on Nim 1.6.20, 2.2.4 and 2.2.10. These checks cover this flow API. Formal performance has not been measured.

### Capacity width in the cost phase

For signed built-in capacity and cost types, the solver selects the capacity width before building the auxiliary network. Each original edge retains its public type. A vertex balance, an auxiliary capacity, and their total can exceed that type. The capacity-only query selects its width from the sum of original lower bounds and uses no cost arithmetic.

Let U be the sum of original upper bounds. Lower bounds and the complemented variable capacities contribute at most U in total. The initial terminal flow contributes at most the sum of lower bounds, itself at most U. Thus the magnitude of every intermediate balance and the sum of positive balances are at most 2U. With signed 64-bit capacities and an int-indexed edge list on a 64-bit target, 2U is strictly below 2^127. The selected width also applies to auxiliary edges and the total demand sent through them.

The excess unit detected when a maximum exceeds Cap.high raises OverflowDefect. An exact maximum equal to Cap.high is accepted. Cost is checked separately. Legacy build materializes demand edges in the public capacity type, so it still requires each original balance and the total original demand to fit Cap. Use can_flow, max_flow or slope directly for a graph whose internal demands need a wider type.
