# Doubling Lowest Common Ancestor

> Use a graph representation whose edge weight type can be inferred from indexing.

## What it does

Find tree LCAs, ancestors at a specified depth, and distances measured in edges.

## Minimal example

```nim
import atcoder/extra/graph/graph_template
import atcoder/extra/tree/doubling_lowest_common_ancestor
var g = initGraph(6)
for edge in [(0,1),(0,2),(1,3),(1,4),(2,5)]: g.addBiEdge(edge[0],edge[1])
let tree = g.initDoublingLowestCommonAncestor()
doAssert tree.lca(3,4) == 1
doAssert tree.dist(3,5) == 4
doAssert tree.ancestor(3,0) == 0 # absolute depth0: the root
doAssert tree.ancestor(3,1) == 1

```

## Recommended APIs

| API | Meaning |
|---|---|
| `g.initDoublingLowestCommonAncestor(r=0)` | Build the doubling table from root r |
| `ancestor(v,h)` | Ancestor at **absolute depth h**, not h edges upward |
| `lca(u,v)` | Lowest common ancestor |
| `dist(u,v)` | Number of edges in the path |
| `dep[v]` | Depth measured from the construction root |

Require0<=h<=dep[v]. To move up k edges, use
`tree.ancestor(v, tree.dep[v]-k)`. Existing API names are retained.

## Contracts and complexity

Use a nonempty connected tree on integer vertices0..<N and a valid root, with
supported adjacency such as GraphTemplate or built StaticGraph. Rebuild after
edge/root changes. Cycles, disconnection and invalid depths are outside the
contract.

Preprocessing/storage cost O(N log N), with O(log N) queries. DFS is recursive,
so deep trees remain limited by process-stack size. Weights are not summed;
store root-to-vertex weighted sums separately when needed.

## Alternatives and practice

Use [HLD](heavy_light_decomposition.html) when paths feed a range structure.
Its `la(v,k)` takes an edge count, unlike this API's absolute depth. Doubling
preprocessing also differs from the AAL linear-time LCA algorithm.

[Tree guide](../../guide/trees.html) · [LCA](https://judge.yosupo.jp/problem/lca) ·
[Jump on Tree](https://judge.yosupo.jp/problem/jump_on_tree)

`tests/documentation/tree_queries.nim` compares36 pairs using independent paths,
distances and ancestors. The stale GraphC-only signature in the old draft is
corrected to match the current generic-G/type-inference implementation.
