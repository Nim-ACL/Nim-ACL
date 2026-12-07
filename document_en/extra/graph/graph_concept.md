# GraphC: a read-only graph constraint

Use this concept to write generic integer-vertex adjacency traversals across storage representations. It does not construct or convert graphs.

## Minimal example

```nim
import atcoder/extra/graph/[graph_concept, static_graph]
proc arcCount[G:GraphC](graph:G):int =
  for u in 0..<graph.len:
    for edge in graph[u]:inc result
var compact=initStaticGraph[int](3)
compact.addBiEdge(0,1)
compact.addBiEdge(1,2)
compact.build()
doAssert arcCount(compact)==4
```

## Public API and requirements

`GraphC` requires an integer `len(g)`, iteration through `g[u]` for an integer `u`, an integer `e.dst`, and an `e.weight` whose type is `g.T`. It does not guarantee source or reverse-edge fields, mutation APIs, connectivity, nonnegative weights, or valid indices. A full traversal over `0..<len(g)` additionally requires that range to be the valid vertex set.

The concept itself adds no runtime work or storage. For array adjacency or built CSR, the example `arcCount` takes $O(n+a)$ time and $O(1)$ additional space, where $a$ counts stored arcs. Each undirected CSR edge contributes two arcs.

## Choosing an API

The example is verified with built [StaticGraph](static_graph.html). The regular [GraphTemplate](graph_template.html) exposes a `len` field but lacks the `len(g)` procedure required here, so it does not satisfy the current concept unchanged. Both representations are not automatically interchangeable through this constraint. Existing algorithms may still require a concrete `Graph` type or other constraints; satisfying this concept does not automatically make every algorithm accept the type. It does not adapt table labels or generated graphs, or translate representation-specific `rev` indices.

Use a concrete graph parameter when generic traversal adds no value. See also the [graph selection guide](graph.html).
