# CompressedRangeFenwickTree2D

Use four compressed Fenwick trees for rectangle addition and rectangle sums. Preregister **every corner of every possible update rectangle**. Points are (x,y); updates/queries use half-open (xBegin,xEnd,yBegin,yEnd). This adds to every unit grid cell inside a rectangle, rather than merely summing a static weighted point set.

A CommutativeGroup supplies identity, operation and inverse. Coordinate scaling uses doubling of the group operation, not a required native multiplication on T. With fixed-width coordinate arithmetic, operations cost O(log²(P+1)), construction at most O(P log²(P+1)), and storage O(P log(P+1)); include coefficient-operation costs for large types.

Unknown update corners are invalid. Query endpoints need not be registered but must be ordered with required integer arithmetic representable. get(x,y) uses a unit rectangle and needs x+1/y+1 representable. Empty updates do nothing. Consider dense storage for small fixed grids and sparse storage for large fixed grids without preregistration.

## Minimal example

> **Nim version or configuration restriction** The v0.5.3 check failed with Nim 1.6.20. It ran with Nim 2.2.4, 2.2.10 (C++, ORC, checks enabled).

```nim
import atcoder/extra/structure/compressed_range_fenwicktree_2d
import atcoder/extra/monoid/monoid
proc plus(a, b: int64): int64 = a + b
proc zero(): int64 = 0
proc negate(a: int64): int64 = -a
type Sum = CommutativeGroupOf(int64, plus, zero, negate)
let corners = @[(x: 0, y: 1), (x: 0, y: 4), (x: 3, y: 1), (x: 3, y: 4)]
var tree = initCompressedRangeFenwickTree2D(corners, Sum)
tree.add(0, 3, 1, 4, 5'i64)
doAssert tree.sum(0, 3, 1, 4) == 45
doAssert tree.get(2, 2) == 5
```

## Selection and verification

See the [range-query guide](../../guide/range_queries.html) and `tests/extra/structure/compressed_range_fenwicktree_2d_contract.nim`. Existing correctness evidence is reused only with source identity; it is not a new Library Checker AC claim.

This factory example skips Nim1.6 because of known Monoid overload/typedesc limitations; earlier failures are retained. No implementation or Nim1.6 candidate is changed here.
