# Prim: MST of the source component

## What it does

Find an MST of the connected component reachable from the selected source in
an undirected graph. Other disconnected components are not processed.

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

`let (cost, edges) = g.prim(s=0)` returns cost and selected Edge values.
An isolated source gives zero/empty edges. Use [Kruskal](kruskal.html) for the
whole graph's spanning forest.

## Contracts and complexity

Require a nonempty undirected GraphTemplate, integer vertices0..<g.len and a
valid source. Calling the default source0 on an empty graph is outside the
contract. Negative/parallel edges work; loops are not selected. Weights need
ordering, addition and construction from zero, with representable sums and
no NaN.

This implementation pushes edges into a heap. For A arcs in the component,
time is O(V + A log(A+1)) and storage O(V+A). With parallel edges, do not
silently substitute a decrease-key implementation's O(E log V) bound.
Equal-weight choices/order are unspecified. Returned edges are original
values, not a new adjacency structure.

## Verification

Use it for a connected MST or one chosen component. The documentation test
and saved Graph Phase1 edge-subset oracle cover the relevant contracts.
