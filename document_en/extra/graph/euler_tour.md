# Euler Tour

`EulerTour` maps every subtree of a tree to a contiguous preorder interval `[tin[v], tout[v])`.

## Supported graph forms

The primary interface accepts a sequence-backed Nim-ACL `Graph`.

A lightweight `seq[seq[int]]` adjacency list is accepted by the same constructor. Both forms share one traversal implementation, and the source graph is not retained.

## Import

~~~nim
import atcoder/extra/graph/graph_template
import atcoder/extra/graph/euler_tour
~~~

## DFS order and subtree boundaries

With neighbors in the insertion order used below, the subtree at vertex 1
occupies preorder indices 1 through 3. Changing neighbor order can produce a different valid DFS order. The exit boundary 4 is excluded.

```text
    0
   / \
  1   2          order: 0 1 3 4 2
 / \             index: 0 1 2 3 4
3   4                   [1, 4) => 1 3 4
```

| Vertex | tin | tout | first |
| --- | ---: | ---: | ---: |
| 0 | 0 | 5 | 0 |
| 1 | 1 | 4 | 1 |
| 2 | 4 | 5 | 7 |
| 3 | 2 | 3 | 2 |
| 4 | 3 | 4 | 4 |

`walk = @[0, 1, 3, 1, 4, 1, 0, 2, 0]` includes each return to a parent.
`first[v]` indexes that walk. `tin[v]` and `tout[v]` are boundaries in
`order`.

### Types, arguments and results

| Call | Input and result | Time / additional space |
| --- | --- | --- |
| `initEulerTour(graph: G, root: int = 0): EulerTour` | root is a zero-based vertex. G supplies indexed adjacency rows with `len` and indexing. Entries are integers or have an int-convertible `dst` / `to`. The input graph is read during preprocessing and then discarded. | O(n) / O(n) for a tree with O(1) row access |
| `len(tour: EulerTour): int` | Number of vertices. | O(1) / O(1) |
| `subtreeRange(tour: EulerTour, vertex: int): tuple[l, r: int]` | The half-open interval corresponding to `order[l..<r]`. | O(1) / O(1) |
| `subtreeSize(tour: EulerTour, vertex: int): int` | Number of vertices in the subtree, including vertex. | O(1) / O(1) |
| `subtreeVertices(tour: EulerTour, vertex: int): seq[int]` | A new sequence in preorder. | O(k) / O(k) for subtree size k |
| `isAncestor(tour: EulerTour, ancestor, descendant: int): bool` | Whether descendant belongs to the subtree of ancestor. A vertex is its own ancestor. | O(1) / O(1) |
| `vertexAt(tour: EulerTour, preorderIndex: int): int` | Vertex at a zero-based preorder index. | O(1) / O(1) |

`parent[root] = root` and `depth[root] = 0`. Vertex IDs and preorder
positions are in `0 ..< n`. Empty, cyclic or disconnected graphs are
outside the contract. The implementation uses `doAssert` for precondition
checks.

## API

~~~nim
proc initEulerTour*[G](
  graph: G,
  root: int = 0
): EulerTour

proc subtreeRange(
  tour: EulerTour,
  vertex: int
): tuple[l, r: int]

proc subtreeSize(
  tour: EulerTour,
  vertex: int
): int
~~~

## Example: Nim-ACL Graph

<!-- nim-line-numbers -->
~~~nim
import atcoder/extra/graph/graph_template
import atcoder/extra/graph/euler_tour

var graph = initGraph(5)

graph.addBiEdge(0, 1)
graph.addBiEdge(0, 2)
graph.addBiEdge(1, 3)
graph.addBiEdge(1, 4)

let tour = initEulerTour(graph)

doAssert tour.subtreeSize(1) == 3
~~~

## Example: adjacency list

<!-- nim-line-numbers -->
~~~nim
import atcoder/extra/graph/euler_tour

var graph = newSeq[seq[int]](5)

proc addEdge(u, v: int) =
  graph[u].add v
  graph[v].add u

addEdge(0, 1)
addEdge(0, 2)
addEdge(1, 3)
addEdge(1, 4)

let tour = initEulerTour(graph)

doAssert tour.subtreeSize(1) == 3
~~~

## Complexity

- build: `O(n)`
- subtree interval: `O(1)`
- memory: `O(n)`

## Related resources

- [AtCoder Algorithm Lectures: オイラーツアーテクニック](https://info.atcoder.jp/entry/algorithm_lectures/euler_tour_technique)
- [Heavy-Light Decomposition](../tree/heavy_light_decomposition.html)
- [AC Library: Fenwick Tree](https://atcoder.github.io/ac-library/production/document_en/fenwicktree.html)
- [AC Library: Segment Tree](https://atcoder.github.io/ac-library/production/document_en/segtree.html)
