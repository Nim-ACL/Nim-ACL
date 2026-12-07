# Kruskal: minimum spanning forest

## What it does

Find a minimum spanning forest across every connected component of an
undirected graph, including disconnected input.

## Minimal example

```nim
import atcoder/extra/graph/[graph_template, kruskal, prim]
var g = initGraph(5)
for edge in [(0,1,4),(0,1,2),(1,2,-1),(0,2,7),(1,1,-100),(3,4,5)]:
  g.addBiEdge(edge[0],edge[1],edge[2])
let (forestCost, forestEdges) = g.kruskal()
let (componentCost, componentEdges) = g.prim(0)
doAssert forestCost == 6 and forestEdges.len == 3
doAssert componentCost == 1 and componentEdges.len == 2
```

## Recommended API

`let (cost, edges) = g.kruskal()` returns total weight and selected Edge values.
For N vertices/C components, the forest has N-C edges. These are values from
the original adjacency, not a newly built Graph. Equal-cost choices/order
are unspecified.

## Contracts and complexity

Use an undirected GraphTemplate on integer vertices0..<g.len, normally built
with `addBiEdge`. Weights need construction from zero, comparison and addition.
Keep sums representable and floating weights ordered/finite rather than NaN.

Negative weights, parallel edges and self-loops are supported; loops are never
selected. Empty input returns zero/empty edges. With A stored arcs, sorting
costs O(A log(A+1)), DSU work O(A alpha(V)), and storage O(V+A). A=2E for the
usual two-arc representation. Recompute after changing weights.

## Alternatives and verification

[Prim](prim.html) returns only the chosen source component. Directed minimum
arborescence is a different task. The documentation test covers disconnection,
negative/parallel edges, loops and empty input. The prior Graph Phase1
edge-subset MST oracle is preserved.

<!-- NIM_ACL_JAPANESE_FACADE_V1 -->
The [Japanese API `最小全域木`](../ja/graph/最小全域木.html) returns the same minimum spanning forest.
<!-- /NIM_ACL_JAPANESE_FACADE_V1 -->
