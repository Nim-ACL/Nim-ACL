# Fenwick Tree

Process point additions and range sums in O(log N). An update adds a value; it does not assign an element.

## Minimal example

```nim
import atcoder/fenwicktree
var fw = initFenwickTree[int](5)
fw.add(1, 7)
fw.add(3, -2)
doAssert fw.sum(1 ..< 4) == 5
doAssert fw[3 .. ^1] == -2
doAssert fw[0 ..< 0] == 0
fw.add(^1, 3)
doAssert fw[0 ..< ^0] == 8
```

## Recommended API

`initFenwickTree[T](n)` constructs a length-n zero array. Existing alternatives are `FenwickTreeType(T).init(n)` and `FenwickTree.getType(T).init(n)`. The internal type has another parameter for its accumulation representation; infer it through a factory rather than writing `FenwickTree[int]`. `fw.init(n)` resets an existing tree to zero.

| Operation | Meaning | Cost |
|---|---|---|
| `fw.add(p,x)` | add x to a[p] | O(log n) |
| `fw.sum(l ..< r)` / `fw[l ..< r]` | sum of [l,r) | O(log n) |
| `fw[l .. r]` | sum including both endpoints | O(log n) |
| construction / reset | initialize n zero values | O(n) |

Point indices must be in 0..n-1 and normalized half-open endpoints satisfy 0≤l≤r≤n. Backward indices such as `^1` work. Use `..< ^0` for a half-open interval ending after the last element; the closed endpoint `.. ^0` is invalid. Empty ranges sum to zero. A length-zero tree has no valid point update.

Integer accumulation uses the corresponding unsigned representation, giving modular wraparound at that type's bit width. Modint uses its coefficient arithmetic. This is not a structure for arbitrary monoids or min/max. n must be nonnegative and O(n) storage must fit. Nim takes a Slice; the C++ ACL spelling `sum(l,r)` is not this public call signature.

For assignments or general folds use Segment Tree; for range updates use Lazy Segment Tree. See [rangeutils](rangeutils.html) for normalized range contracts.

## Existing verification example

@{example.fenwick_practice}

`init(0)` resets an existing tree to an empty one.
