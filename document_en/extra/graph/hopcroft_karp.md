# Bipartite matching and minimum vertex covers

Choose as many edges as possible without using a vertex twice. This optimizes the number of edges, unlike a weighted [assignment problem](hungarian.html).

## Minimal example

```nim
import atcoder/extra/graph/hopcroft_karp
var matching = initHopcroftKarp(3, 3)
for edge in [(0,0), (0,1), (1,1), (2,1), (2,2)]:
  matching.add_edge(edge[0], edge[1])
let pairs = matching.maximum_matching()
doAssert pairs.len == 3
let cover = matching.minimum_vertex_cover()
doAssert cover[0].len + cover[1].len == pairs.len
let stable = matching.maximum_stable_set()
doAssert stable[0].len + stable[1].len == 6 - pairs.len
```

## Recommended API

`initHopcroftKarp(n,m)` creates n left and m right vertices. `add_edge(u,v)` connects a left index in 0..<n to a right index in 0..<m. Finish adding edges before querying. Matching and cover results are cached; edge insertion after a query is not an incremental-update contract.

`maximum_matching()` returns one maximum matching as a sequence of (left,right) pairs. The old documentation's `maximum_maching` spelling was incorrect. Do not rely on which optimum is selected when several exist.

`minimum_vertex_cover()` returns a (left sequence,right sequence) selecting at least one endpoint of every edge, with minimum cardinality. Its cardinality equals the matching size.

`maximum_stable_set()` returns the complementary **maximum independent set**, containing no adjacent pair. The previous description of a minimum independent set and `minimum_stable_set` did not match the implementation.

## Additional API and preconditions

`minimum_edge_cover()` is also exported, but the source still labels it untested. An edge cover can exist only without isolated vertices. This function does not promise to report isolated vertices as an error and is outside this page's verified minimal example. An edge cover and a vertex cover are different objects.

Empty sides and isolated vertices are meaningful for matching, vertex covers and independent sets. Parallel edges cannot increase matching cardinality. DFS is recursive, so process stack limits still apply. Use counts that can actually be allocated; the old 10^8 statement is not a practical memory guarantee.

## Complexity and alternatives

Let V=n+m and E be the edge count. Construction takes O(V), insertion amortized O(1), and storage O(V+E). The standard Hopcroft–Karp upper bound is O((V+E)√V). Cover queries first compute a matching if needed; minimum vertex cover then takes O(V+E).

The present `maximum_stable_set()` repeatedly checks membership in sequences and can take O(n²+m²+E), so the additional APIs are not uniformly O(E). Returned value sequences also incur their normal copy costs.

Use [MaxFlow](../../maxflow.html) for capacity/flow models, or [Hungarian](hungarian.html) for weighted complete assignment. The example, covering conditions and empty graph are checked on three compiler versions. The untested edge-cover routine remains explicitly unqualified.
