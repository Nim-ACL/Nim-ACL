# Path queries on dynamic forests (Link-Cut Tree)

Add and remove edges of a forest and aggregate values along the path between two connected vertices. For a fixed tree, see [Heavy-Light Decomposition](../tree/heavy_light_decomposition.html) for path and subtree queries.

## v0.5.3 compile-failure reproducer

This path cannot compile node assignment in v0.5.3. For a fixed tree, use the [Heavy-Light Decomposition example](../tree/heavy_light_decomposition.html).

> **Nim version or configuration restriction** The v0.5.3 check failed with Nim 1.6.20, 2.2.4, 2.2.10.

```nim
import atcoder/extra/structure/link_cut_tree

proc merge(a, b: int): int = a + b
var forest = initLinkCutTree(merge, 0)
let a = forest.alloc(2)
let b = forest.alloc(3)
let c = forest.alloc(5)
forest.link(a, b)
forest.link(b, c)

forest.evert(a)
forest.expose(c)
doAssert c.sum == 10
forest.evert(b)
forest.cut(c)
doAssert forest.get_root(a) != forest.get_root(c)
```

## Usage and requirements

Build vertices with `alloc(x)` and join distinct trees using `link(child,parent)`. Use `evert(child)` first if needed to make child a root. `cut(child)` removes the edge from child to its current parent. To remove a known edge, make its parent endpoint the root before cutting. Links must preserve the forest and cuts must refer to existing edges.

To query a path u→v in the same tree, call `evert(u)` followed by `expose(v)`, then read `v.sum`. Use `get_root` to check connectivity when needed. Aggregation must be associative with an identity value. Supply the reversal function when the aggregate depends on direction. Links, cuts, rerooting and path exposure use amortized O(log n) splay operations. The nodes use O(n) storage.

Practice with [dynamic tree vertex add and path sum](https://judge.yosupo.jp/problem/dynamic_tree_vertex_add_path_sum).

[Choosing how to query changing graphs and past connectivity](../../guide/trees.html)

## Rooted queries

`get_root(x)` finds the current represented root. `get_kth(x,k)` follows k edges towards that root, with x at index zero. Invalid indices return nil. `lca(u,v)` returns the deepest common ancestor, or nil for distinct trees. The rooted query fix was verified with a randomized dynamic-forest oracle on Nim 1.6.20, 2.2.4 and 2.2.10.
