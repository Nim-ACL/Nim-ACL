# Tree diameter and path midpoint

Find a maximum-distance vertex pair and its path in a tree with nonnegative edge weights, using two DFS passes.

## Minimal example

```nim
import std/algorithm
import atcoder/extra/graph/graph_template
import atcoder/extra/tree/tree_diameter
var g = initGraph(4)
g.addBiEdge(0, 1, 2)
g.addBiEdge(1, 2, 3)
g.addBiEdge(1, 3, 1)
let answer = g.treeDiameter()
doAssert answer.len == 5
doAssert answer.path == @[2, 1, 0] or answer.path == @[0, 1, 2]
doAssert centroid(@[0, 1, 2, 3]) == @[1, 2]

```

## Contracts and alternatives

`treeDiameter(g)` returns `(len: weight type, path: seq[vertex])`. Use a nonempty, connected undirected tree with explicit integer vertices 0..N-1. No loops, parallel edges or cycles. Edge weights must be nonnegative and path sums must fit. The choice and direction among equally long paths are not fixed.

A single vertex returns length zero and a one-vertex path; an empty graph is invalid. The example imports standard algorithm for `fill`. DFS recursion can use linear stack space. Both time and auxiliary storage are O(N).

`centroid(path)` in this module returns the **middle one or two vertices of a nonempty sequence**. It is not a subtree-size tree centroid and not necessarily the distance midpoint of a weighted path. Use [centroid decomposition](centroid_decomposition.html) for the tree-separator structure.
