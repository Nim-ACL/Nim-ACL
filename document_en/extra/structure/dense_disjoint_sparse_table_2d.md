# Two-dimensional Disjoint Sparse Table

Aggregate a rectangle of a static grid using disjoint blocks. Nonidempotent operations such as addition are supported.

## Minimal example

> **Nim version or configuration restriction** The v0.5.3 check failed with Nim 1.6.20. It ran with Nim 2.2.4, 2.2.10 (C++, ORC, checks enabled).

```nim
import atcoder/extra/structure/dense_disjoint_sparse_table_2d
import atcoder/extra/monoid/monoid
proc plus(a,b:int64):int64 = a+b
proc zero():int64 = 0
type Sum = CommutativeMonoidOf(int64,plus,zero)
let values = @[@[3'i64,1,7],@[4'i64,2,9]]
let table = initDenseDisjointSparseTable2D[Sum](values,Sum)
doAssert table.prod(0,2,0,3)==26 and table[1,2]==9
```

## Recommended APIs and contracts

Construct with `initDenseDisjointSparseTable2D[CM](values,CM)` or `(height,width,CM)`. The dimension form fills with the identity. APIs are `prod(rowBegin,rowEnd,colBegin,colEnd)`, `allProd()`, `get(row,col)` / `table[row,col]`, and `height()` / `width()`. Use a commutative monoid; idempotence is unnecessary. Commutativity makes the two-dimensional decomposition independent of fold order, unlike a general noncommutative one-dimensional DST.

Ranges are half-open `[rowBegin,rowEnd) × [colBegin,colEnd)`, with ordered endpoints inside the grid. Empty rectangles return the identity. Input rows must be rectangular; use the dimension constructor for zero rows with a positive width. There are no updates. Values follow ordinary Nim copying rules.

## Implementation costs

For positive H,W, construction and storage are $O(HW\log(H+1)\log(W+1))$. A rectangle uses at most three monoid operations. However, **this implementation locates the highest set bit using a shift loop**, taking $O(\log(H+1)+\log(W+1))$ level-selection steps. A fixed-width int bounds that loop by its bit width; this is not an unconditional constant-step query implementation. Cell and dimension reads are $O(1)$. Internal sizes and arithmetic must fit their types and available memory.

## Choosing a structure

For min/max, also compare [DenseSparseTable2D](dense_sparse_table_2d.html). Dense static sums are simpler with prefix sums; use [DenseSegTree2D](dense_segtree_2d.html) when updates are required. The main use case here is a general static commutative monoid. Regression: `tests/extra/structure/dense_disjoint_sparse_table_2d_contract.nim`.

## Versions and validation scope

This example is checked on Nim 2.2.4/2.2.10 with C++/refc/checked. Nim 1.6.20 has an existing Monoid import/overload ambiguity; it is not newly supported by this documentation change. The unchanged known failure is not rerun: this example's1.6 execution is SKIP. Library source is unchanged.

Matrix element types depend on CM, so this example uses the existing explicit `[CM]` argument. Do not assume inference from the final typedesc argument alone.
