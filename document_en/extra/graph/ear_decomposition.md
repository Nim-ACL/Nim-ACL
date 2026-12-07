# Ear decomposition of an undirected graph

Build ears from DFS tree edges and non-tree edges, and group them by connected component. Each pair `(u, i)` refers to adjacency slot i of vertex u.

## Minimal example

```nim
import atcoder/extra/other/sliceutils
import atcoder/extra/graph/[ear_decomposition, graph_template]

var g = initGraph(3)
g.addBiEdge(0, 1, 1)
g.addBiEdge(1, 2, 1)
g.addBiEdge(2, 0, 1)
let ears = ear_decomposition(g)
doAssert ears.len == 1
doAssert ears[0].len == 1
doAssert ears[0][0].len == 3
for (u, slot) in ears[0][0]:
  doAssert g[u][slot].dst in 0..<3
```

## Contract and alternatives

Number the vertices from zero and use `addBiEdge` to populate the reverse-edge indices. Also import `sliceutils`. Traversal takes O(V+E) time and uses stack space proportional to DFS depth. A component can have an empty list of ears. See [LowLink](lowlink.html) when you only need bridges or 2-edge-connected components.
