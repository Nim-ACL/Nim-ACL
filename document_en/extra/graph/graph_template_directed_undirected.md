# Graph with direction encoded in its type (experimental)

This alternate adjacency-list implementation distinguishes directed and undirected graphs through a type parameter. This page documents an existing experimental API. Prefer the regular [GraphTemplate](graph_template.html) for new general-purpose solutions.

## Verified basic example

```nim
import atcoder/extra/graph/graph_template_directed_undirected
var directed = initDirectedGraph[int](3)
directed.addEdge(0,1,5)
doAssert directed[0][0].dst == 1 and directed[0][0].weight == 5
let undirected = initUndirectedGraph[int](3, @[0, 1], @[1, 1], @[7, 9])
doAssert undirected[0][0].dst == 1 and undirected[1][0].dst == 0
for u, edges in undirected:
  for i, edge in edges:
    let reverse = undirected[edge.dst][edge.rev]
    doAssert reverse.dst == u and reverse.rev == i and reverse.weight == edge.weight
```

## APIs and complexity

`initDirectedGraph[T](n)` builds a directed graph; `initUndirectedGraph[T](n)` builds an undirected graph. Both use `addEdge(u,v,w)`, which also inserts the reverse edge in the undirected form. The default weight is1. Integer vertices must lie in `0..<n`, and a nonnegative vertex count must fit memory. The undirected array overloads take source and destination arrays of equal length, with an optional weight array of the same length.

`Graph[T,directed]` is a sequence of adjacency sequences. Edges expose `src`, `dst`, `weight`, and, only in the undirected form, `rev`. `initEdge` and weight-based `<` are also defined. Internally the direction tags are `int` for directed and `void` for undirected; the example lets constructors infer those tags.

Ordinary adjacency-list bounds apply: $O(n)$ construction, amortized $O(1)$ insertion, degree-proportional traversal, and $O(n+m)$ storage. An undirected `rev` indexes the opposite entry, which points back to the original index. A self-loop uses two distinct entries in the same adjacency list. The array constructors preserve insertion order and cost $O(n+m)$.

## Compatibility and limits

The similarly named regular graph APIs have different types and insertion semantics: regular `addEdge` inserts one direction, and regular `addBiEdge` inserts an undirected edge. Do not mechanically replace an undirected insertion between these modules. Importing both may also cause name collisions; prefer the regular implementation or separate the modules.

[CSR](static_graph.html) is another representation with a separate build-then-read contract.
