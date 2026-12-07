# Compressed 2D Segment Tree

Register sparse point coordinates once, then replace point values and fold arbitrary rectangles.

## Minimal example

> **Nim version or configuration restriction** The v0.5.3 check failed with Nim 1.6.20. It ran with Nim 2.2.4, 2.2.10 (C++, ORC, checks enabled).

```nim
import atcoder/extra/structure/compressed_segtree_2d
proc plus(a, b: int): int = a + b
proc zero(): int = 0
type Sum = CommutativeMonoidOf(int, plus, zero)
var tree = initCompressedSegTree2D(@[(x: -5, y: 2), (x: 8, y: 2)], Sum)
tree.set(-5, 2, 4)
tree.combineAt(8, 2, 7)
doAssert tree.prod(-10, 9, 0, 3) == 11
tree.set(-5, 2, 1)
doAssert tree.allProd() == 8
doAssert tree.pointCount == 2
doAssert not tree.containsPoint(0, 2)
```

## Construction and recommended API

`initCompressedSegTree2D(points,CM)` registers every coordinate that may be updated; duplicate coordinate pairs are combined into one slot, initially CM.e(). A `CommutativeMonoidOf(S,op,e)` descriptor states the required commutative-monoid contract.

For gradual registration, use `initCompressedSegTree2DBuilder()`, `addPoint(x,y)` (or existing `registerPoint`), `addPoints(points)` and `build(CM)`. A built tree has fixed topology. Adding points to the builder does not change an existing tree.

`set(x,y,value)` replaces a registered point, while `combineAt(x,y,value)` applies op(current,value). `get(x,y)`, `tree[x,y]` and assignment `tree[x,y]=value` access the same slots. `containsPoint` tests registration, and `pointCount` counts distinct coordinate pairs. A shared y coordinate at different x values remains separate; set recomputes ancestors from both children.

## Rectangle queries and contracts

`prod(xLeft,xRight,yLeft,yRight)` folds `[xLeft,xRight) × [yLeft,yRight)`. Query endpoints need not be registered and coordinates may be negative. Empty rectangles return the identity; the current implementation also treats reversed intervals as empty. `allProd()` folds all registered points.

Point operations require an **exact registered pair**, including get. An unregistered read does not mean an identity-valued point. Mutating public xs/ys/segt directly invalidates the coordinate mapping. The algebra must be associative, commutative and have a two-sided identity; no compiler proof is performed. Payload arithmetic and index/allocation calculations must fit their types.

## Complexity and alternatives

Let N be the number of input pairs, including duplicates. Construction sorts a y list independently at each ancestor, taking O(N log²(N+1)) worst-case time and O(N log(N+1)) space. Set/combineAt/prod take O(log²(N+1)), get/containsPoint O(log(N+1)), and allProd O(1), assuming constant-time operations and copies. The former O(N log N) construction description omitted these repeated sorts.

Choose [DenseSegTree2D](dense_segtree_2d.html) for a dense grid, or [SparseSegTree2D](sparse_segtree_2d.html) when update coordinates are not known in advance. See the [range-query guide](../../guide/range_queries.html). A persistent snapshot is not part of this API; reference payloads retain their normal Nim ownership semantics.

## Compatibility and practice

The example is tested on Nim 2.2.4/2.2.10. The unchanged Monoid dependency has a pre-existing import ambiguity on Nim 1.6.20. The repository contract is `tests/extra/structure/compressed_segtree_2d_contract.nim`. Library Checker's Point Add Rectangle Sum is related practice; a local example run is not an online submission certificate.
