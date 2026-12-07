# Centroid decomposition

Recursively split a tree at subtree-size centroids and build a centroid tree using the original vertex IDs.

## Minimal example

```nim
import atcoder/extra/graph/graph_template
import atcoder/extra/tree/centroid_decomposition
var g = initGraph(3)
g.addBiEdge(0, 1)
g.addBiEdge(1, 2)
let (root, tree) = centroidDecomposition(g)
doAssert root == 1
doAssert tree.len == 3
doAssert tree[root].len == 2

```

`centroidDecomposition(g,root=0)` returns `(centroidRoot, centroidTree)`. Returned edges are bidirectional. The routine does not also create a parent table, ancestor distances or query answers; root the result and store the additional information needed by the problem.

Use a nonempty connected undirected tree with integer vertices 0..N-1. root is the initial search vertex, not a requested output centroid. Weights do not affect selection: component sizes are counted by vertices. Loops, parallel edges, cycles and unvisited forest components are outside this demonstrated contract.

Time is O(N log N), auxiliary space O(N), and centroid-tree depth O(log N). Internal subtree-size DFS is recursive and may still reach depth N. For path folds consider HLD, and for distance/ancestor queries consider LCA. `tree_diameter.centroid(path)` merely finds the middle of a vertex sequence.
