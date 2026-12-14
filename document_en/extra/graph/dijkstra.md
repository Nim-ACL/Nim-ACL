# Dijkstra and 0–1 BFS

> For v0.5.3, use the distance to test reachability. Call `path` only on reached vertices.

Compute shortest distances with nonnegative weights and reconstruct paths from the same search result. Multiple sources are supported.

## Minimal example

> **Nim version or configuration restriction** The v0.5.3 check failed with Nim 1.6.20. It ran with Nim 2.2.4, 2.2.10 (C++, ORC, checks enabled).

```nim
import atcoder/extra/graph/[graph_template, dijkstra]
import atcoder/extra/other/inf
var g = initGraph(5)
g.addEdge(0, 1, 2)
g.addEdge(1, 2, 1)
g.addEdge(2, 3, 1)
g.addEdge(0, 2, 5)
var d = g.dijkstra(0)
doAssert d[3] == 4
doAssert d.path(3) == @[0, 1, 2, 3]
doAssert d[4] == int.inf
var multiple = g.dijkstra(@[0, 3])
doAssert multiple[3] == 0

```

## API

`var d = g.dijkstra(s)` uses a binary heap; `g.dijkstra01(s)` uses a deque for weights zero or one. s may be a vertex or a sequence of sources, all initialized with distance zero. The example uses explicit zero-based integer vertices. Ordinary Dijkstra takes a mutable graph, and result access also needs a mutable result variable.

`d[v]` is the distance, `d.prev(v)` the predecessor, and `d.path(v)` a vertex sequence. Check that a distance is below `T.inf` before calling `path`. A source's path contains that source. Unset predecessors are distinct from source self-links; see [DijkstraResult](dijkstra_result.html). Equal-distance paths have no lexicographic or edge-ID ordering guarantee.

## Preconditions and cost

Heap Dijkstra requires nonnegative edge weights; 0–1 BFS requires exactly zero or one. Distance addition must fit and finite answers must remain below `T.inf`. An empty graph has no valid source. Use [Bellman–Ford](bellman_ford.html) for negative edges or [Warshall–Floyd](warshall_floyd.html) for all pairs.

For an explicit graph with V vertices and E adjacency entries, single-source heap Dijkstra costs O(V + E log(E+1)) time and O(V+E) extra space. For a source sequence of length K the general bound is O(V + (E+K) log(E+K+1)) time and O(V+E+K) space, accounting for parallel edges and duplicate sources. The deque implementation costs O(V+E+K). Implicit adjacency generation, hashing and ID conversion have their own costs.

The [Radix Heap variant](dijkstra_radix_heap.html) is a separate module, not an API supplied by this import. See the [selection guide](../../guide/shortest_paths.html).

The standalone multidimensional implementation can be used on Nim 1.6.20. The ordinary heap-Dijkstra instantiation can still trigger the existing compiler FieldDefect on that version. This restriction also affects calling both variants together.
