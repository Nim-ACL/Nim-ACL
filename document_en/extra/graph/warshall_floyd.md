# Warshall–Floyd

Compute all-pairs shortest distances from an adjacency matrix, especially for small or dense graphs.

## Minimal example

```nim
import atcoder/extra/graph/warshall_floyd
import atcoder/extra/other/inf
let unreachable = int.inf
let matrix = @[@[0, 3, 10], @[unreachable, 0, 4], @[unreachable, unreachable, 0]]
let d = warshallFloyd(matrix)
doAssert d[0, 2] == 7
doAssert d.path(0, 2) == @[0, 1, 2]
doAssert d[2, 0] == unreachable
doAssert matrix[0][2] == 10

```

## Initialization and API

`warshallFloyd(dist)` takes a square sequence of sequences. Set diagonal entries to zero and missing edges to **the weight type's `T.inf`**. An arbitrary large number does not match the implementation's unreachable check. Minimize parallel-edge weights before constructing the matrix.

Read distances with `d[s,t]` or `d[s][t]`, and reconstruct vertex sequences with `d.path(s,t)`. Check reachability first: legacy reconstruction returns `@[s,t]` even for an unreachable pair. A diagonal pair with no intermediate vertex returns `@[s,s]`. With a negative cycle, distances do not represent finite shortest paths and recursive reconstruction need not terminate. A negative `d[v,v]` can be used by the caller to identify negative cycles and affected pairs.

Negative edges are allowed; finite additions must fit and remain below the sentinel. An empty matrix gives an empty result with no valid index. Time is O(N³); distances and intermediates use O(N²) space. Reconstructing an ordinary simple path takes time proportional to its output length. Consider [single-source algorithms](../../guide/shortest_paths.html) for sparse graphs.
