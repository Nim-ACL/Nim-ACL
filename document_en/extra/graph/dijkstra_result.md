# Dijkstra Result: distances and paths

Read distances and reconstruct paths to vertices reached by a nonnegative shortest-path search.

## Minimal runnable example

> **Nim version or configuration restriction** The v0.5.3 check failed with Nim 1.6.20. It ran with Nim 2.2.4, 2.2.10 (C++, ORC, checks enabled).

```nim
import atcoder/extra/graph/[graph_template, dijkstra]
var g = initGraph(3)
g.addEdge(0, 1, 2)
g.addEdge(1, 2, 3)
var shortest = g.dijkstra(0)
doAssert shortest[2] == 5
doAssert shortest.path(2) == @[0, 1, 2]
```

## Requirements and alternatives

Call `path(v)` only for a finite distance. In v0.5.3, `contains(v)` checks stored entries, which can exist for unreachable vertices. Check the distance against `T.inf` before reconstructing a path. Reconstruction is linear in the path length. [Dijkstra](dijkstra.html)
