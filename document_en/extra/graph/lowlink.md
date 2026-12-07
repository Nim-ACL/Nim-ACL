# LowLink: articulation vertices and bridges

## What it does

Find articulation vertices and bridges of an undirected graph. The existing
GraphTemplate adapter reuses the shared iterative low-link implementation.

## Minimal example

```nim
import atcoder/extra/graph/[graph_template, lowlink]
var g = initGraph(5)
for edge in [(0,1),(1,2),(2,0),(2,3),(3,4),(3,4),(1,1)]:
  g.addBiEdge(edge[0],edge[1])
let cuts = g.LowLink()
doAssert cuts.articulation.len == 2
doAssert 2 in cuts.articulation and 3 in cuts.articulation
doAssert cuts.bridge.len == 1
```

## Recommended API

`g.LowLink()` returns `(articulation: seq[int], bridge: seq[(int,int)])`.
The latter are endpoint pairs, not persistent edge IDs. Results need not be
sorted; do not attach direction to an undirected bridge.

## Contracts and complexity

Use an undirected GraphTemplate with integer vertices0..<g.len, normally
built with `addBiEdge`. Manually inserted non-loop arcs must have matching
reverse multiplicities; one-direction-only data is not a valid representation.

Disconnected graphs and parallel edges are supported. The adapter ignores
GraphTemplate self-loops because they affect neither bridges nor articulation
vertices. The separate `UndirectedGraph.addEdge` contract rejects self-loops.
Paired arcs with `rev == -1` are matched by endpoints. The shared core skips
only the parent edge, preserving parallel-edge behavior.

Time and additional storage are O(V+E), with normal hash-table assumptions
for endpoint pairing. The core uses an explicit DFS stack. Empty graphs
return empty results; weights are ignored.

## Alternatives and verification

Use [Undirected Decomposition](undirected_decomposition.html) for edge IDs and
biconnected components. [SCC](../../scc.html) is a different directed-graph task.
Keep the representations distinct. See `tests/documentation/graph_selection.nim`
and the saved Graph Phase1 independent oracle; a new usage check is not a new
whole-graph audit.
