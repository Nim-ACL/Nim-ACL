# CompressedDualFenwickTree2D

Apply rectangle additions using preregistered corners and query any point. Register update rectangles with builder.registerRectangle, then build. Unknown update corners are invalid; point queries may use arbitrary integer coordinates. Rectangles are half-open. This is distinct from the range variant that returns rectangle sums.

A CommutativeGroup is required. For P registered points, construction is at most O(P log²(P+1)), storage O(P log(P+1)), and updates/point access O(log²(P+1)). Include nonconstant coefficient-operation costs. Empty updates do nothing; reversed rectangles are invalid. Existing Monoid-factory limitations on Nim1.6 are kept separate from Nim2 verification.

## Minimal example

> **Nim version or configuration restriction** The v0.5.3 check failed with Nim 1.6.20. It ran with Nim 2.2.4, 2.2.10 (C++, ORC, checks enabled).

```nim
import atcoder/extra/structure/compressed_dual_fenwicktree_2d
import atcoder/extra/monoid/monoid
proc plus(a, b: int64): int64 = a + b
proc zero(): int64 = 0
proc negate(a: int64): int64 = -a
type Sum = CommutativeGroupOf(int64, plus, zero, negate)
var builder = initCompressedDualFenwickTree2DBuilder()
builder.registerRectangle(0, 3, 1, 4)
var tree = builder.build(Sum)
tree.add(0, 3, 1, 4, 5'i64)
doAssert tree.get(2, 2) == 5
doAssert tree.get(3, 2) == 0
```

## Selection and verification

See the [range-query guide](../../guide/range_queries.html) and `tests/extra/structure/compressed_dual_fenwicktree_2d_contract.nim`. Existing correctness evidence is reused only with source identity; it is not a new Library Checker AC claim.

This factory example skips Nim1.6 because of known Monoid overload/typedesc limitations; earlier failures are retained. No implementation or Nim1.6 candidate is changed here.
