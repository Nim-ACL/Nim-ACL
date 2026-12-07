# Two-dimensional Sparse Table

Query minima, maxima and similar aggregates in a static rectangular grid. Query blocks overlap, so combining a value with itself must leave it unchanged.

## Minimal example

> **Nim version or configuration restriction** The v0.5.3 check failed with Nim 1.6.20. It ran with Nim 2.2.4, 2.2.10 (C++, ORC, checks enabled).

```nim
import atcoder/extra/structure/dense_sparse_table_2d
import atcoder/extra/monoid/monoid
proc smaller(a,b:int):int = min(a,b)
proc infinity():int = int.high
type Min = CommutativeMonoidOf(int,smaller,infinity)
let values = @[@[3,1,7],@[4,2,9]]
let table = initDenseSparseTable2D[Min](values,Min)
doAssert table.prod(0,2,0,3)==1 and table[1,2]==9
```

## APIs and algebra

`initDenseSparseTable2D[CM](values, CM)` builds from `seq[seq[CM.value_type]]`. `initDenseSparseTable2D(height,width,CM)` fills the grid with `CM.e()`. `height()` / `width()` return dimensions; `get(row,col)` / `table[row,col]` read a cell; `prod(rowBegin,rowEnd,colBegin,colEnd)` folds a half-open rectangle; `allProd()` folds the whole grid.

Require associativity, an identity, commutativity and additionally **idempotence**, `CM.op(x,x)==x`. The CommutativeMonoid type check does not prove idempotence. Min, max, gcd, bitwise AND and OR are typical choices with suitable identities. General sums, xor and products do not satisfy the overlapping-block requirement.

## Ranges, complexity and ownership

Require `0<=rowBegin<=rowEnd<=H` and `0<=colBegin<=colEnd<=W`. Empty rectangles return the identity. Zero dimensions can be constructed, but have no valid cell. Input rows must have equal lengths; use the dimension constructor to represent zero rows with a positive logical width.

For positive H,W, construction and storage are $O(HW\log(H+1)\log(W+1))$, plus $O(H+W)$ for logarithm tables. A rectangle query combines four blocks with at most three monoid operations in $O(1)$; cell and dimension access are $O(1)$. Bounds assume constant-time operations and value copies. There are no post-build updates or generic deep-snapshot guarantees for referenced payloads. All indices, power-of-two sizes and allocations must fit their types and memory.

## Choosing a structure

Without idempotence, use [DenseDisjointSparseTable2D](dense_disjoint_sparse_table_2d.html). With updates, use [DenseSegTree2D](dense_segtree_2d.html). A dense static sum needs less storage with a two-dimensional prefix sum. Regression: `tests/extra/structure/dense_sparse_table_2d_contract.nim`.

## Versions and validation scope

This example is checked on Nim 2.2.4/2.2.10 with C++/refc/checked. Nim 1.6.20 has an existing Monoid import/overload ambiguity; it is not newly supported by this documentation change. The unchanged known failure is not rerun: this example's1.6 execution is SKIP. Library source is unchanged.

Matrix element types depend on CM, so this example uses the existing explicit `[CM]` argument. Do not assume inference from the final typedesc argument alone.
