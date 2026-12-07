# Dense two-dimensional Dual Segment Tree

Apply actions to rectangles of a dense grid and read the current value of a single cell. This does not aggregate the sum or minimum of a query rectangle.

## Minimal example

> **Nim version or configuration restriction** The v0.5.3 check failed with Nim 1.6.20. It ran with Nim 2.2.4, 2.2.10 (C++, ORC, checks enabled).

```nim
import atcoder/extra/structure/dense_dual_segtree_2d
import atcoder/extra/monoid/monoid
proc plus(a,b:int64):int64 = a+b
proc zero():int64 = 0
type Sum = CommutativeMonoidOf(int64,plus,zero)
type Mapper = object
proc mapping(_:typedesc[Mapper],action,value:int64):int64 = value+action
var tree = initDenseDualSegTree2D(3,4,0'i64,Sum,Mapper)
tree.apply(0,2,1,4,7'i64)
tree.apply(1,3,0,2, -2'i64)
doAssert tree[1,1]==5 and tree[2,3]==0
```

## Recommended APIs

Construct with `initDenseDualSegTree2D(height,width,initialValue,FM,Mapper)` or `(values,FM,Mapper)`. `apply(rowBegin,rowEnd,colBegin,colEnd,action)` updates a half-open rectangle. `get(row,col)` / `tree[row,col]` returns a cell; `height()` / `width()` returns dimensions. There is no later initial-value setter or rectangle aggregate API.

FM is a commutative monoid of actions. `mapping(Mapper,action,value)` must preserve the identity and composition laws, including `mapping(e,x)=x`. The value type S does not itself require an aggregation monoid. Commutativity is needed when tags from the two-dimensional paths are combined; this does not preserve the chronology of arbitrary noncommutative updates.

## Bounds, costs and copying

Dimensions are nonnegative, points lie inside the grid, and rectangle endpoints satisfy `0<=begin<=end<=dimension`. Empty updates do nothing. Input rows must have equal lengths. For positive H,W, construction and storage are $O(HW)$, and rectangle application and cell reads take $O(\log(H+1)\log(W+1))$. Even zero dimensions allocate minimum tag sizes, so a general space bound is $O((H+1)(W+1))$. Operations, mapping and value copies are assumed constant-time.

Repeated initial values and matrix construction use normal value copying, not independent deep clones of referenced payloads. Power-of-two dimensions, doubled array lengths and arithmetic must fit int and memory.

## Choosing a structure

For a small fixed point set, compare [CompressedDualSegTree2D](compressed_dual_segtree_2d.html). For a huge online fixed grid, compare [SparseDualSegTree2D](sparse_dual_segtree_2d.html). Rectangle aggregates need a suitable Lazy/Fenwick structure and its own action contract. Regression: `tests/extra/structure/dense_dual_segtree_2d_contract.nim`.

## Versions and validation scope

This example is checked on Nim 2.2.4/2.2.10 with C++/refc/checked. Nim 1.6.20 has an existing Monoid import/overload ambiguity; it is not newly supported by this documentation change. The unchanged known failure is not rerun: this example's1.6 execution is SKIP. Library source is unchanged.
