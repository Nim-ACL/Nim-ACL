# Heavy-Light Decomposition

> Use ordinary indexable adjacency lists to construct HLD with v0.5.3.

## What it does

Split a tree path into a small number of contiguous ranges, then use an existing
Segment Tree or another range structure. The decomposition does not store the
application's values or updates.

## Minimal example

```nim
import atcoder/extra/graph/graph_template
import atcoder/extra/tree/heavy_light_decomposition
import atcoder/segtree
var g = initGraph(6)
for edge in [(0,1),(0,2),(1,3),(1,4),(2,5)]: g.addBiEdge(edge[0],edge[1])
let hld = g.initHeavyLightDecomposition()
let values = @[1,2,3,4,5,6]
var ordered = newSeq[int](g.len)
for v in 0 ..< g.len: ordered[hld.in_a[v]] = values[v]
proc plus(a,b:int):int = a+b
proc zero():int = 0
var segment = initSegTree[int](ordered,plus,zero)
proc rangeSum(l,r:int):int = segment.prod(l ..< r)
doAssert hld.query(3,5,0,rangeSum,plus) == 16

```

## Recommended APIs

| API | Meaning |
|---|---|
| `g.initHeavyLightDecomposition(s=0)` | Decompose from root s; infer the returned type |
| `in_a[v]`, `out_a[v]` | Half-open subtree interval `[in_a[v],out_a[v])` |
| `rev[i]`, `head[v]`, `par[v]` | Vertex at a position, heavy-chain head, parent |
| `la(v,k)` | Ancestor k edges above v;0<=k<=depth(v) |
| `lca(u,v)`, `dist(u,v)` | LCA and distance measured in edges |
| `query(u,v,unit,q,combine,edge=false)` | Aggregate half-open q(l,r) ranges |
| `query(u,v,unit,q,f,s,edge=false)` | Existing form with intermediate f and final s |
| `add(u,v,q,edge=false)` | Invoke q(l,r) for each half-open range |
| `get_heavy_path(g,u)` | Heavy vertices/light-child lists from a chain head u |

`sz`, `heavy_child`, `heavy_path` and `light_child` are also public. Direct
mutation can violate invariants. The internal returned type need not be named.

## Contracts and complexity

Use a nonempty connected tree, vertices0..<N and a valid root. Rebuild after
changing edges. Cycles, disconnection and invalid roots are outside the input
contract. Construction uses recursive DFS, so deep trees remain subject to
process-stack limits.

Construction/storage are O(N); lca/la take O(log N). A path has O(log N)
ranges, and query/add include the caller's callback cost. O(log N) range
operations give O(log² N) path operations. A subtree is a single range.

The example uses a commutative sum. Simply passing string concatenation does
not automatically preserve the requested u-to-v direction. Design forward and
backward aggregates and the existing f/s combination rules explicitly.

With `edge=true`, exclude the LCA position and store each edge at its child
vertex. `dist` counts edges, not weights. `get_heavy_path` allocates output
lists and visits the chain's vertices and adjacent edges.

## Alternatives and learning

Use [Doubling LCA](doubling_lowest_common_ancestor.html) for ancestor/LCA-only
queries, or [Euler Tour](../graph/euler_tour.html) for subtree-only operations.
See the [tree guide](../../guide/trees.html). HLD `la(v,k)` uses an edge count;
Doubling `ancestor(v,h)` instead uses an absolute depth.

[Lecture](https://info.atcoder.jp/entry/algorithm_lectures/heavy_light_decomposition) ·
[Vertex Add Path Sum](https://judge.yosupo.jp/problem/vertex_add_path_sum)

`tests/documentation/tree_queries.nim` checks36 pairs against independent paths,
callback vertex sets, LCA, distances and ancestors. Existing heavy-path tests
are retained.
