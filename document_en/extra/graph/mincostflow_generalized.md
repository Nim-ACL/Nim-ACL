# Minimum-cost flow with negative edges

Find the minimum cost for the amount of source-to-sink flow that can be routed. Choose the initial potential computation to match the cost signs and the graph structure.

## Minimal example with a negative edge in a DAG

```nim
import atcoder/extra/graph/mincostflow_generalized

var g = initMCFGraph[int, int, GRAPHTYPE_DAG](3)
g.add_edge(0, 1, 2, -3)
g.add_edge(1, 2, 2, 1)
g.add_edge(0, 2, 1, 4)
let (amount, cost) = g.flow(0, 2, 3)
doAssert (amount, cost) == (3, 0)
```

## API and requirements

Create a graph with `initMCFGraph[Cap, Cost, Mode](n)` and add edges with `add_edge(u, v, cap, cost)`. Use zero-based vertices, distinct source and sink, and nonnegative capacities and flow limits. `flow(s, t, limit)` returns `(cap, cost)`. If the returned amount is less than limit, the requested amount could not be sent.

- `GRAPHTYPE_POSITIVEEDGE` requires nonnegative original edge costs.
- `GRAPHTYPE_DAG` permits negative costs on a directed acyclic input graph.
- `GRAPHTYPE_GENERAL` initializes potentials with Bellman–Ford-style relaxation. It skips edges with zero capacity during initialization. Use it on inputs without negative cycles among the edges that can carry flow.

Both `flow` and `slope` modify the residual flow. For a separate query, start from a fresh graph or clear its flow with `reset()`. Distances, potentials and cost products must fit the chosen integer types. Residual storage takes O(V+E) space. Running time depends on the number of shortest augmenting paths. The DAG and GENERAL initialization costs are O(V+E) and O(VE), respectively.

Edges with zero capacity and zero stored flow create no usable residual edge. Constructing their residual representation does not require the negation of their cost. A nonzero residual capacity still requires representable reverse costs. A later capacity update rebuilds the residual graph from the original edge cost. In the lower-bound wrapper, zero additional capacity can coexist with positive fixed flow. Fixed lower-bound cost accounting is a separate issue.

### Current slope limitation

If the first marginal cost is −1, the current implementation drops the origin `(0, 0)`. In the DAG consisting of a single edge of capacity 1 and cost −1, `slope(0, 1, 1)` returns only the point `(1, -1)`. If you only need the total flow and cost, use `flow`.

For nonnegative costs, prefer [ACL MinCostFlow](../../mincostflow.html). For per-vertex balances or edge lower bounds, see [minimum-cost B-flow](bflow.html).

## Updating an edge

`set_edge(id, cap, cost)` updates the capacity and cost of an edge and preserves its endpoints and stored flow. Use `reset()` for a fresh solve after earlier flow. Supply a nonnegative capacity and cost and keep any retained flow feasible.

```nim
import atcoder/extra/graph/mincostflow_generalized

var g = initMCFGraph[int, int, GRAPHTYPE_POSITIVEEDGE](2)
let id = g.add_edge(0, 1, 1, 4)
g.set_edge(id, 3, 2)
doAssert g.flow(0, 1) == (3, 6)
g.reset()
doAssert g.get_edge(id).flow == 0
```

Reachability is tracked separately from the stored distance, so Cost.high can be finite. The reduced distances and objective arithmetic must still fit the declared types. At the existing overflow boundary, a reachable residual path beyond the distance type is reported as OverflowDefect instead of being confused with unreachability.
