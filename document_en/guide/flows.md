# Choosing a flow solver

| Problem | Choose | Inputs |
|---|---|---|
| Move as much as possible from a source to a sink | [Max flow](../maxflow.html) | Edge capacities, with no costs. |
| Find minimum cost as a function of source-to-sink flow | [ACL-compatible min-cost flow](../mincostflow.html) | Source, sink and nonnegative edge costs. Use slope for the breakpoints of the flow-cost curve. |
| Satisfy multiple fixed supply and demand vertices | [B-flow](../extra/graph/bflow.html) | Vertex balances and edge lower and upper bounds and costs. The result contains feasibility and total cost. |
| Choose the result cost type with vertex balances | [Cost scaling](../extra/graph/mcf_costscaling.html) | Use solveAs to choose the returned cost type. |

Delivering two units at cost four per unit costs eight, including the unit required by the edge lower bound.

```nim
import atcoder/extra/graph/bflow

var g = initBFlow[int, int](2)
g.addSupply(0, 2)
g.addDemand(1, 2)
g.addEdge(0, 1, 1, 3, 4)
doAssert g.solve() == (true, 8)
```

This B-flow example runs on the tested Nim 2.2 releases. On Nim 1.6.20 the cost-scaling initializer fails to resolve its type arguments.
