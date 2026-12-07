# Choosing shortest path algorithms

> Use Nim 2.2 for the Graph example below. Macro type resolution fails with Nim 1.6.20.

> For v0.5.3, use the distance to test reachability. Call `path` only on reached vertices.

## Choose by task

| Task | Library | Conditions |
|---|---|---|
| Unweighted | [dijkstra01](../extra/graph/dijkstra.html) | Use dijkstra01 with every weight equal to one, in O(V+E). |
| Weights zero or one | [dijkstra01](../extra/graph/dijkstra.html) | dijkstra01 supports 0/1 weights and multiple sources. |
| Nonnegative weights | [Dijkstra](../extra/graph/dijkstra.html) | Negative edges are outside the contract; avoid distance overflow. |
| Single source with negative edges | [Bellman-Ford](../extra/graph/bellman_ford.html) | Distinguish reachable negative cycles from unreachable vertices. |
| All pairs on small graphs | [Floyd-Warshall](../extra/graph/warshall_floyd.html) | O(V³) time and O(V²) space. |
| Immutable adjacency after construction | [CSR / StaticGraph](../extra/graph/static_graph.html) | Import directly; the Graph facade does not export this module. |

## Preconditions and tradeoffs

Use the existing distance and predecessor result for path restoration. Equal-distance paths do not imply lexicographically minimal restoration. Check multi-source initialization or add a virtual source without changing path costs.

## Examples and detailed contracts

Follow the references above for minimal examples, type parameters and complexity.

[Library index](../index.html)

## Get distance and path from the same search

This graph has only zero-cost and unit-cost edges. For arbitrary nonnegative edge weights, use dijkstra.
With dijkstra01, the bound applies to individual edge weights. Total distances can exceed one.

```nim
import atcoder/extra/graph/[graph_template, dijkstra]

var g = initGraph(4)
g.add_edge(0, 1, 0)
g.add_edge(1, 2, 1)
var shortest = g.dijkstra01(0)
doAssert shortest[2] == 1
doAssert shortest.path(2) == @[0, 1, 2]
```

This path reconstruction example runs on the tested Nim 2.2 releases. Nim 1.6.20 with C++ and ORC reports a FieldDefect while checking it.
