# Graph with direction encoded in its type (experimental)

This alternate adjacency-list implementation distinguishes directed and undirected graphs through a type parameter. This page documents an existing experimental API. Prefer the regular [GraphTemplate](graph_template.html) for new general-purpose solutions.

## Verified basic example

```nim
import atcoder/extra/graph/graph_template_directed_undirected
var directed = initDirectedGraph[int](3)
directed.addEdge(0,1,5)
doAssert directed[0][0].dst == 1 and directed[0][0].weight == 5
var undirected = initUndirectedGraph[int](3)
undirected.addEdge(0,1,7)
doAssert undirected[0][0].dst == 1 and undirected[1][0].dst == 0
```

## APIs and complexity

`initDirectedGraph[T](n)` builds a directed graph; `initUndirectedGraph[T](n)` builds an undirected graph. Both use `addEdge(u,v,w)`, which also inserts the reverse edge in the undirected form. The default weight is1. Integer vertices must lie in `0..<n`, and a nonnegative vertex count must fit memory. The undirected example uses distinct endpoints.

`Graph[T,directed]` is a sequence of adjacency sequences. Edges expose `src`, `dst`, `weight`, and, only in the undirected form, `rev`. `initEdge` and weight-based `<` are also defined. Internally the direction tags are `int` for directed and `void` for undirected; the example lets constructors infer those tags.

Ordinary adjacency-list bounds apply: $O(n)$ construction, amortized $O(1)$ insertion, degree-proportional traversal, and $O(n+m)$ storage. An undirected `rev` is intended to index the opposite adjacency list, but its current values have a bug.

## Compatibility and limits

The similarly named regular graph APIs have different types and insertion semantics: regular `addEdge` inserts one direction, and regular `addBiEdge` inserts an undirected edge. Do not mechanically replace an undirected insertion between these modules. Importing both may also cause name collisions; prefer the regular implementation or separate the modules.

**Reverse-index bug:** after inserting one edge0–1 in an empty three-vertex graph, `g[1][0].rev` is1 instead of0. Do not use this representation for reverse-edge traversal. The basic adjacency example succeeds separately from the reverse-index regression, which fails on all three tested versions.

Array constructors exist in the source, but an earlier audit recorded inconsistent generic arguments in the undirected form. They are not recommended or requalified here. Only basic constructors and explicit insertions are verified by this example. It does not certify self-loops, compatibility with every algorithm, or every generic instantiation. Sample graph-building statements at the module tail also run on import. The implementation is retained for compatibility.

For edge lists, initialize a graph and add edges one by one. [CSR](static_graph.html) is another representation with a separate build-then-read contract.
