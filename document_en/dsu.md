# DSU (disjoint set union)

Merge sets, test connectivity and read component sizes. It can maintain connectivity while adding undirected edges, but does not store the edges themselves.

## Minimal example

```nim
import atcoder/dsu
let d = initDSU(4)
discard d.merge(0, 1)
doAssert d.same(0, 1)
doAssert not d.same(0, 2)
doAssert d.size(0) == 2
let alias = d
discard alias.merge(1, 2)
doAssert d.size(0) == 3
doAssert d.groups().len == 2
```

## API and ownership

`initDSU(n)` creates n singleton sets numbered 0..n-1. `merge(a,b)` returns the representative after merging and is discardable. If already connected, it returns that component's representative. `same(a,b)` tests connectivity, `leader(a)` returns a representative, and `size(a)` returns the component size. A representative need not be the smallest vertex and may change after merging.

**DSU is a ref object.** `let other = d` aliases the same structure rather than taking an independent snapshot. A let binding can mutate the DSU. Even leader/same/size queries can modify internal paths through compression. Persistence and rollback are separate APIs; consider Persistent DSU when those are required.

`groups()` returns one vertex sequence per component. Depend on neither inner nor outer ordering. A size-zero DSU returns an empty list.

## Preconditions and cost

n must be nonnegative with O(n) storage available. Every vertex argument must be in 0..n-1. Construction takes O(n). Union by size and path compression give amortized O(α(n)) merge/same/leader/size operations. Groups traverses and compresses the fixed parent forest in O(n) time and uses O(n) additional/result space.

## Japanese API facade (experimental)

<!-- NIM_ACL_JAPANESE_FACADE_V1 -->
~~~nim
import "atcoder/extra/ja/structure/素集合データ構造"
var uf = 素集合データ構造を初期化(4)
discard uf.併合(0, 1)
doAssert uf.同じ集合か(0, 1)
~~~
The canonical `initDSU`, `merge`, `same`, `leader`, `size`, and `groups` APIs remain available.
<!-- /NIM_ACL_JAPANESE_FACADE_V1 -->

## Existing verification example

@{example.dsu_practice}
