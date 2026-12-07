# CompressedFenwickTree2D

Preregister all update points, then use compressed Fenwick storage for online point additions and rectangle sums. Coordinates are (x,y); rectangle arguments (xLeft,xRight,yLeft,yRight) define a half-open rectangle. New unknown update points cannot be inserted. Duplicate registrations are normalized; an empty registered set is valid.

A CommutativeGroup is required. Construct with `initCompressedFenwickTree2D(points,Group)`, or builder addPoint/registerPoint/addPoints followed by build. APIs include containsPoint, pointCount, add, prefixSum, sum, get/[], and allSum. Updates require registered coordinates; query boundaries can be arbitrary ordered integers.

For P registered points, construction is at most O(P log²(P+1)), storage O(P log(P+1)), and ordinary updates/queries O(log²(P+1)). The caller guarantees identity, associativity, inverses and commutativity; the compiler does not prove algebraic laws. Use CompressedSegTree2D for general folds and point assignment.

## Minimal example

> **Nim version or configuration restriction** The v0.5.3 check failed with Nim 1.6.20. It ran with Nim 2.2.4, 2.2.10 (C++, ORC, checks enabled).

```nim
import atcoder/extra/structure/compressed_fenwicktree_2d
import atcoder/extra/monoid/monoid
proc plus(a, b: int64): int64 = a + b
proc zero(): int64 = 0
proc negate(a: int64): int64 = -a
type Sum = CommutativeGroupOf(int64, plus, zero, negate)
var tree = initCompressedFenwickTree2D(@[(x: 1, y: 2), (x: 3, y: 4)], Sum)
tree.add(1, 2, 7'i64)
doAssert tree.sum(0, 3, 0, 4) == 7
doAssert tree.get(1, 2) == 7
```

## Selection and verification

See the [range-query guide](../../guide/range_queries.html) and `tests/extra/structure/compressed_fenwicktree_2d_contract.nim`. Existing correctness evidence is reused only with source identity; it is not a new Library Checker AC claim.

This factory example skips Nim1.6 because of known Monoid overload/typedesc limitations; earlier failures are retained. No implementation or Nim1.6 candidate is changed here.
