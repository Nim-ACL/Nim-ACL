# Rectangle actions and reads on registered points

Apply rectangle actions to a sparse set of registered integer-coordinate points and read individual values. No dense coordinate grid is allocated.

## Minimal example

> **Nim version or configuration restriction** The v0.5.3 check failed with Nim 1.6.20. It ran with Nim 2.2.4, 2.2.10 (C++, ORC, checks enabled).

```nim
import atcoder/extra/structure/compressed_dual_segtree_2d
import atcoder/extra/monoid/monoid
proc plus(a,b:int64):int64 = a+b
proc zero():int64 = 0
type Sum = CommutativeMonoidOf(int64,plus,zero)
type Mapper = object
proc mapping(_:typedesc[Mapper],action,value:int64):int64 = value+action
var builder = initCompressedDualSegTree2DBuilder(int64,Sum,Mapper)
builder.addPoint(-5,2,10'i64)
builder.addPoint(100,9,20'i64)
var tree = builder.build()
tree.apply(-10,0,0,3,7'i64)
doAssert tree[-5,2]==17 and tree[100,9]==20
doAssert tree.pointCount()==2 and not tree.containsPoint(0,0)
```

## Construction and APIs

Call `initCompressedDualSegTree2DBuilder(S,FM,Mapper)`, register `builder.addPoint(x,y,initialValue)`, then `builder.build()`. Duplicate coordinates cause ValueError during build. Building does not consume the builder; another point set can be built separately, but that does not add points to an existing tree.

`tree.apply(xLeft,xRight,yLower,yUpper,action)` acts only on registered points in the half-open rectangle. Boundaries need not be registered coordinates. `get(x,y)` / `tree[x,y]` reads a registered point and raises ValueError otherwise. `containsPoint(x,y)` checks membership; `pointCount()` returns its size. Empty point sets are allowed. There is no later point insertion, initial-value setter or rectangle aggregate.

FM is a commutative monoid of actions, and `mapping(Mapper,f,x)` obeys the identity and composition laws. Arbitrary chronological noncommutative updates are outside this contract. S is copied by ordinary Nim rules, without a generic deep-clone guarantee for references.

## Costs and limits

For N points, construction sorts the y-list in each x-node separately: $O(N\log^2(N+2))$ time and $O(N\log(N+2))$ storage. Application and point reads take $O(\log^2(N+2))$; counting is $O(1)$; membership is expected $O(1)$ under normal hash-table assumptions. A group or ring is unnecessary: a commutative action monoid suffices. Add operation, mapping, copying and hashing costs when nonconstant. Coordinates, lengths and arithmetic must fit their types.

## Choosing a structure

Use [DenseDualSegTree2D](dense_dual_segtree_2d.html) for a dense grid, or compare [SparseDualSegTree2D](sparse_dual_segtree_2d.html) when points cannot be listed in advance on a fixed grid. CompressedDualFenwickTree2D is another option for additive actions with inverses. Regression: `tests/extra/structure/compressed_dual_segtree_2d_contract.nim`.

## Versions and validation scope

This example is checked on Nim 2.2.4/2.2.10 with C++/refc/checked. Nim 1.6.20 has an existing Monoid import/overload ambiguity; it is not newly supported by this documentation change. The unchanged known failure is not rerun: this example's1.6 execution is SKIP. Library source is unchanged.
