# Strong Orientation

Orient a connected bridgeless undirected graph to make it strongly connected.
The exported routine is spelled **strong_orienation**, preserving the existing
API. The import path is spelled strong_orientation.

## Minimal example

```nim
import atcoder/extra/graph/[graph_template, strong_orientation]
var g = initGraph(3)
let edges = @[initEdge(0, 1, 0), initEdge(1, 2, 1), initEdge(2, 0, 2)]
for edge in edges: g.addBiEdge(edge)
let direction = strong_orienation(g, edges)
doAssert direction.len == edges.len
```

## Recommended API

```nim
proc strong_orienation[G: Graph](g: G; es: Edges[G.T, G.U]): seq[int]
```

The result contains1 for the direction of es[i] and-1 for its reverse. Store
edge indexi in each corresponding graph edge's integer weight field, including
both halves of an undirected edge. These weights are edge IDs, not costs.
The usual representation is initGraph(N), with vertices0..<N.

## Contracts and complexity

Use addBiEdge and keep edge IDs consistent with es. Parallel edges and loops
are distinguished by ID. Strong connectivity of the whole output requires a
connected bridgeless input. The implementation processes disconnected
components separately; empty input returns an empty sequence. It does not
return a feasibility flag or report bridges. Use LowLink if that check is needed.
Time is O(N+M), additional space O(N+M); recursive DFS is subject to stack limits.

## Applications and alternatives

See [ARC111D](https://atcoder.jp/contests/arc111/tasks/arc111_d),
[LowLink](lowlink.html), [SCC](../../scc.html) and
[GraphTemplate](graph_template.html).
The old reference's differently spelled call and O(N) complexity were corrected;
no implementation API was renamed or aliased.
