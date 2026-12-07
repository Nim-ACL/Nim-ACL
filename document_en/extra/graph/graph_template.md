# Graph Template

> For v0.5.3 use `initGraph` and insert weighted edges with `addEdge` or `addBiEdge`; the edge-list factory fix is unavailable.

Build mutable adjacency lists with directed or undirected edges. The usual vertex set is `0..<n`, and the default weight type is `int`. Other forms support named vertices or generated neighbors.

## Minimal example

> **Nim version or configuration restriction** The v0.5.3 check failed with Nim 1.6.20. It ran with Nim 2.2.4, 2.2.10 (C++, ORC, checks enabled).

```nim
import atcoder/extra/graph/graph_template
var graph = initGraph(3)
graph.addEdge(0,1,3)
graph.addBiEdge(1,2,4)
doAssert graph[0][0].dst == 1 and graph[0][0].weight == 3
doAssert graph[1][0].rev == 0 and graph[2][0].rev == 0
graph.addBiEdge(2,2,9)
doAssert graph[2].len == 2 and graph[2][1].rev == 1
var values = graph.initNodeArray(-1)
values[2][] = 9
doAssert values.contains(1) and values[1][] == -1 and values[2][] == 9
```

## Recommended APIs

| Operation | API | Meaning |
| --- | --- | --- |
| Integer vertices | `initGraph(n)` / `initGraph(n, int64)` | Allocate empty adjacency lists |
| Directed edge | `g.addEdge(u, v, w)` | Append one outgoing edge |
| Undirected edge | `g.addBiEdge(u, v, w)` | Normally append both directions |
| Traverse neighbors | `for e in g[u]` | Read `src`, `dst`, `weight`, `rev` |
| Build from arrays | Insert edges into `initGraph` | Use `addEdge` or `addBiEdge` |
| Per-vertex storage | `g.initNodeArray(defaultValue)` | Grow storage as indices are accessed |

Omitted weights are 1. The array constructors also accept unweighted `a, b`. Pass equally sized endpoint `seq[int]` arrays and, when weighted, an equally sized `seq[T]`. Endpoints must be zero-based and inside `0..<n`.

## Contracts and complexity

Integer-vertex construction takes $O(n)$, edge insertion amortized $O(1)$, and traversing one adjacency list takes time proportional to its outdegree. Array construction takes $O(n+m)$; storage is $O(n+m)$. The vertex count is nonnegative and must fit available memory. In `Edge[T,U]`, `T` is the weight type and `U` the vertex type. `initEdge` constructs an edge, `@edge` reads its weight, and `<` compares weights.

Directed edges normally have `rev = -1`. For `addBiEdge`, `rev` is an index **inside the opposite adjacency list**, not a global edge ID. A self-loop is stored once and points to its own index. Parallel edges remain distinct. Algorithms that require reverse edges need a graph built with the appropriate bidirectional insertions. Direct edits to `g.adj` must preserve those links.

### Noninteger vertices

`initGraph(n, id, T)` infers the vertex type from `id: proc(u:U):int`. Map valid vertices injectively into `0..<n`, and keep that mapping stable throughout construction and traversal. Algorithms can use it to index working arrays.

`initGraph(T, U)` constructs table-backed adjacency. Some uses require a caller import of `std/tables`:

```nim
import std/tables
import atcoder/extra/graph/graph_template
var named = initGraph(int, string)
named.addEdge("start", "goal", 7)
doAssert named["start"][0].dst == "goal"
doAssert named["start"][0].weight == 7
doAssert named.len == 0
```

Its `len` stays 0; it does not count discovered labels. Accessing an unknown `g[u]` inserts an empty list. Hashing, equality and label-copy costs apply; integer-array bounds do not automatically transfer to this representation. Check that the chosen algorithm supports it.

### Generated neighbors

`initGraph(n, id, adj)` also accepts a `proc(u:U):seq[(U,T)]` or closure iterator. ID-free `initGraph(adj)` overloads have `len = 0`. Neighbors are generated on demand, rather than changed through `addEdge` or `addBiEdge`. Generation costs contribute to traversal costs. Iterator adjacency is copied for iteration; `adj_by_id` provides traversal by an internal index. Check the representation-specific traversal API and the consuming algorithm's type constraints. Keep generated adjacency stable during a search.

### NodeArray ownership and allocation

`a[u]` returns a pointer: use `a[u][]` to read or write. Integer/ID storage initially has length 0, unless an optional initial `len` is supplied. Access grows it through the requested index, filling intermediate slots with the default value. `u in a` means **storage has been allocated**, not that a search visited the vertex. Negative indices are invalid. Later growth can invalidate pointers; do not retain them across expansion. Defaults containing `ref` values follow ordinary assignment semantics and may share payloads. This is not an independent deep snapshot per vertex.

## Choosing a representation

Use this module for ordinary incremental construction. [StaticGraph](static_graph.html) collects undirected edges, calls `build()` once, and stores CSR adjacency; its `rev` is a global array index. [The graph facade](graph.html) imports a bounded set of existing algorithms. [GraphC](graph_concept.html) is a structural read-only constraint, but this Graph type's `len` field alone does not satisfy its `len(g)` procedure requirement. See the concept page for this limitation.

Use [Dijkstra](dijkstra.html) for nonnegative-weight shortest paths and [LowLink](lowlink.html) for bridges and articulation points in undirected graphs. [ABC191 E](https://atcoder.jp/contests/abc191/tasks/abc191_e) is a practice problem about the shortest positive closed walk at each vertex. Constructing a graph does not establish every algorithm's preconditions.
