# Dense 2D Segment Tree

Replace grid elements and fold rectangular regions of a dense grid.

## Minimal example

> **Nim version or configuration restriction** The v0.5.3 check failed with Nim 1.6.20. It ran with Nim 2.2.4, 2.2.10 (C++, ORC, checks enabled).

```nim
import atcoder/extra/structure/dense_segtree_2d
import atcoder/extra/monoid/monoid
proc plus(a, b: int64): int64 = a + b
proc zero(): int64 = 0
type Sum = CommutativeMonoidOf(int64, plus, zero)
var tree = initDenseSegTree2D(2, 3, Sum)
tree.set(1, 2, 7'i64)
doAssert tree.prod(0, 2, 1, 3) == 7
doAssert tree.get(0, 0) == 0
doAssert tree.allProd() == 7
```

## Recommended API

Use `initDenseSegTree2D(height,width,CM)`, or the constructor accepting a rectangular `seq[seq[S]]`. Methods are `set(row,col,x)`, `get(row,col)`, `prod(rowBegin,rowEnd,colBegin,colEnd)` and `allProd()`. `tree[row,col]` reads a point; use set for replacement.

## Contracts and cost

CM must be a commutative monoid: the implementation does not promise a globally observable order for a two-dimensional decomposition. The compiler does not prove this law. Dimensions are nonnegative; point indices lie within the grid. Rectangles are half open, with ordered endpoints within the corresponding dimension. Empty rectangles fold to the identity. Initial rows must have equal widths.

Both dimensions are padded to powers of two. Construction and storage take O(max(1,H) max(1,W)); even if one dimension is zero, the other still receives padding. Set/prod take O(log(H+1) log(W+1)); get/allProd take O(1), counting monoid operations and copies as O(1). Dimension arithmetic, allocation sizes and payload arithmetic must fit their integer types and available memory.

## Alternatives and verification

Use this for a dense grid. Compare [CompressedSegTree2D](compressed_segtree_2d.html) for known sparse coordinates and [SparseSegTree2D](sparse_segtree_2d.html) when points cannot be registered ahead of time. See the [range-query guide](../../guide/range_queries.html).

The repository contract is `tests/extra/structure/dense_segtree_2d_contract.nim`. Rectangle-sum tasks on [Library Checker](https://judge.yosupo.jp/) are useful practice; local examples and contract tests do not imply online-judge certification.

Nim 1.6.20 has an inherited overload ambiguity when importing the Monoid dependency. Distinguish that from the passing Nim 2.2.4/2.2.10 example results.
