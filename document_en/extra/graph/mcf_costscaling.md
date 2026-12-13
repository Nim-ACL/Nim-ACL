# Minimum-cost flow by cost scaling

Send flow from supplies to demands at minimum cost under edge capacities. Edge costs may be negative integers.

## Minimal example

```nim
import atcoder/extra/graph/mcf_costscaling

var g = initMCFCostScaling[int, int, 1, 20](3)
g.addSupply(0, 2)
g.addDemand(2, 2)
discard g.addEdge(0, 2, 2, 6)
let first = g.addEdge(0, 1, 2, -1)
let second = g.addEdge(1, 2, 2, 3)
doAssert g.solve() == 4
doAssert g.getEdge(first).flow == 2
doAssert g.getEdge(second).flow == 2
```

## API and requirements

`addSupply(v, amount)` and `addDemand(v, amount)` adjust the net supply of a zero-based vertex. Use nonnegative edge capacities. Ensure that supplies and demands balance and the graph can route them under the capacities. `solve()` returns the cost and updates the residual state. Read the flow on an original edge with `getEdge(id).flow`.

Use `solveAs(RetCost)` to accumulate the result in a different cost type. The implementation scales costs by V+1 and uses negated costs on reverse edges. In addition to the final total, ensure that intermediate costs, potentials and flow amounts fit their types. Each scaling phase scans residual edges and adjusts flow. The work depends on the cost range and residual network, and residual storage is O(V+E).

Use [minimum-cost B-flow](bflow.html) if you need feasibility checking or lower bounds on edge flows. For source-to-sink flow with nonnegative original costs, use [ACL MinCostFlow](../../mincostflow.html).

Initialization selects the first representable epsilon phase directly, under the existing requirements that capacities, potentials, intermediate arithmetic and costs fit their types. This fix addresses initialization. Remaining boundary overflows in relaxation and relabeling are still outside those requirements.
