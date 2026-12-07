# Rectangle actions on a huge fixed grid

Apply rectangle updates without registering point coordinates in advance on a fixed `(height,width)` grid. Nodes are allocated only where needed, rather than creating a dense array.

## Minimal example

> **Nim version or configuration restriction** The v0.5.3 check failed with Nim 1.6.20. It ran with Nim 2.2.4, 2.2.10 (C++, ORC, checks enabled).

```nim
import atcoder/extra/structure/sparse_dual_segtree_2d
import atcoder/extra/monoid/monoid
proc plus(a,b:int64):int64 = a+b
proc zero():int64 = 0
type Sum = CommutativeMonoidOf(int64,plus,zero)
var tree = initSparseDualSegTree2D(1_000_000,1_000_000,Sum)
tree.apply(4,8,900,1000,7'i64)
tree.apply(5,6,950,951, -2'i64)
doAssert tree[5,950]==5 and tree[4,899]==0
```

## APIs and algebra

Construct with `initSparseDualSegTree2D(height,width,CM)`. `apply(rowLeft,rowRight,colLeft,colRight,value)` combines an update over a half-open rectangle. `get(row,col)` / `tree[row,col]` returns the combined value; `height()` / `width()` returns fixed dimensions. Updates and reads both use `CM.value_type`, initially `CM.e()`; there is no separate S/Mapper interface.

CM is a commutative monoid; inverses and idempotence are unnecessary. Tags combined along the two-dimensional paths must not depend on order. Arbitrary chronological noncommutative updates are outside this contract.

## Boundaries and storage

Negative dimensions raise ValueError. Invalid points, reversed rectangles or out-of-grid endpoints raise IndexDefect. Respect `0<=begin<=end<=dimension`. Empty updates allocate nothing. An untouched valid point returns the identity. Reads do not increase stored node counts, but temporary copying is a separate cost. Dimensions, indices and arithmetic must fit their types. Ordinary value copying is not an independent deep snapshot of referenced payloads.

## Complexity caveat

Tree traversal visits $O(\log(H+1)\log(W+1))$ nodes. After U updates, stored-node count is bounded by $O(1+U\log(H+1)\log(W+1))$. However, current `readPayload` returns a column arena by value, and update/read paths can copy its entire sequence. **Do not assume an unconditional logarithmic runtime bound.** Add the copy cost of each visited row node's column arena. Actual copies depend on types, compiler and optimization; formal timing/RSS is separate.

## Choosing a structure and diagnostics

When points can be registered first, compare [CompressedDualSegTree2D](compressed_dual_segtree_2d.html); for a small grid, use [DenseDualSegTree2D](dense_dual_segtree_2d.html). [SparseSegTree2D](sparse_segtree_2d.html) instead supports the opposite point-update/rectangle-aggregate direction.

Regression: `tests/extra/structure/sparse_dual_segtree_2d_contract.nim`. `debugOuterNodeCount` / `debugTotalInnerNodeCount` are exported only with `naclSparseDualSegTree2DContract` defined. The source's temporary label does not establish the same API-freeze certificate as another structure. This documents existing exports, without adopting a new API.

## Versions and validation scope

This example is checked on Nim 2.2.4/2.2.10 with C++/refc/checked. Nim 1.6.20 has an existing Monoid import/overload ambiguity; it is not newly supported by this documentation change. The unchanged known failure is not rerun: this example's1.6 execution is SKIP. Library source is unchanged.

A counted-copy coefficient on Nim 2.2.4/2.2.10, C++/refc/checked observed22/40/205 copies for a point read after1/8/64 point-sized range updates. These are fixture-specific diagnostics, not formal time/RSS measurements or copy-count guarantees for every type.
