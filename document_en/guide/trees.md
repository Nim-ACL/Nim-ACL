# Choosing tree algorithms

## Choose by task

| Task | Library | Conditions |
|---|---|---|
| Lowest common ancestor | [LCA](../extra/tree/doubling_lowest_common_ancestor.html) | Doubling preprocessing and queries; not linear-time LCA preprocessing. |
| Decompose a path into intervals | [Heavy-Light Decomposition](../extra/tree/heavy_light_decomposition.html) | Preserve orientation for noncommutative products. |
| Flatten subtrees | [Euler Tour](../extra/graph/euler_tour.html) | Tree flattening differs from an Euler trail through every edge. |
| DP for every root | [Rerooting](../extra/tree/rerooting.html) | Separate associative aggregation from transfer across an edge. |

## Preconditions and tradeoffs

Check the tree precondition, root and parent-edge handling. GraphTemplate and StaticGraph support may differ by algorithm.

## Examples and detailed contracts

Follow the references above for minimal examples, type parameters and complexity.

[Library index](../index.html)

## Distinguish the ancestor arguments

| Existing API | Second argument | Move up k edges |
|---|---|---|
| `hld.la(v,k)` | Edge count k | `hld.la(v,k)` |
| `doubling.ancestor(v,h)` | Absolute depth h from the root | `doubling.ancestor(v,doubling.dep[v]-k)` |

Require0<=k<=depth(v). `dist(u,v)` counts edges, not weights. An HLD subtree is
one half-open `[in_a[v],out_a[v])` interval; a path has multiple intervals, so
include the underlying range-structure cost. See the
[HLD sum example](../extra/tree/heavy_light_decomposition.html) and
[Doubling contract](../extra/tree/doubling_lowest_common_ancestor.html).
A direction-sensitive noncommutative path fold needs different combination
rules from a commutative sum.

## Changing edges and querying past connectivity

| Operation | Choose | Requirement |
|---|---|---|
| Query connectivity after insertions and deletions | [Offline Dynamic Connectivity](../extra/graph/offline_dynamic_connectivity.html) | Register the intervals during which edges exist in advance. |
| Undo speculative merges | [Rollback DSU](../extra/structure/rollback_dsu.html) | Undo the merge history back to a saved position. |
| Apply merges in time order and query a past time | [Partially Persistent DSU](../extra/structure/partially_persistent_dsu.html) | Update times are nondecreasing. Queries can inspect earlier times. |
| Branch from an existing version | [Persistent DSU](../extra/structure/persistent_dsu.html) | merge returns a new version. Retain the original to compare the branches. |
| Link or cut a forest online and query tree paths | [Link-Cut Tree](../extra/structure/link_cut_tree.html) | The graph must remain a forest. |

This example tests connectivity after a temporary merge and then restores the saved state.

```nim
import atcoder/extra/structure/rollback_dsu

var uf = initRollbackDSU(3)
discard uf.merge(0, 1)
let snap = uf.snapshot()
discard uf.merge(1, 2)
doAssert uf.same(0, 2)
uf.rollback(snap)
doAssert uf.same(0, 1)
doAssert not uf.same(0, 2)
```
