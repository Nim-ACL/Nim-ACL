# Range utilities

Normalize Nim slices and backward indices into half-open integer endpoints.
Fenwick trees, segment trees and other structures reuse these small templates;
each consumer still decides which range types it accepts.

## Minimal example

```nim
import atcoder/rangeutils
let values = @[10,20,30,40,50,60,70,80]
doAssert halfOpenEndpoints(2..4) == (2,5)
doAssert halfOpenEndpoints(2..<2) == (2,2)
doAssert values.halfOpenEndpoints(2 .. ^1) == (2,8)
doAssert values.halfOpenEndpoints(^3 ..< 7) == (5,7)
doAssert values.halfOpenEndpoints(0 ..< ^0) == (0,8)
doAssert values.halfOpenEndpoints(^0 ..< ^0) == (8,8)
doAssert (values ^^ (^1)) == 7
```

## Import

```nim
import atcoder/rangeutils
```

## APIs

| API | Purpose |
|---|---|
| `RangeType` | The four combinations of integer and backward endpoints |
| `IndexType` | `int` or `BackwardsIndex` |
| `halfOpenEndpoints(p: Slice[int])` | Return `(p.a,p.b+1)` without a container |
| `container.halfOpenEndpoints(p: RangeType)` | Normalize endpoints using the container length where needed |
| `container ^^ index` | Convert one integer or backward index to an integer |

```nim
type RangeType =
  Slice[int] |
  HSlice[int, BackwardsIndex] |
  HSlice[BackwardsIndex, int] |
  Slice[BackwardsIndex]
```

The type declaration above describes the exported union; import the module
rather than redeclaring it in a solution.

## Supported ranges

For a container of length8:

| Range | Meaning | Normalized `[l,r)` |
|---|---|---|
| `2..4` | Both endpoints included | `[2,5)` |
| `2..<5` | Right endpoint excluded | `[2,5)` |
| `2 .. ^1` | Through the last element | `[2,8)` |
| `^3 .. ^1` | Two backward endpoints | `[5,8)` |
| `^3 .. 6` | Backward left endpoint | `[5,7)` |
| `^3 ..< 7` | Backward left, half-open | `[5,7)` |
| `^3 ..< 5` | Empty range | `[5,5)` |
| `0 ..< ^0` | The whole container | `[0,8)` |
| `^0 ..< ^0` | Empty range at the end | `[8,8)` |
| `0 .. ^0` | Closed endpoint is not clamped | `[0,9)` |

`^k` becomes `container.len-k`. Thus `^1` denotes the last element and `^0`
denotes the position just after it. Use `0 ..< ^0` for the whole range.
The closed form `0 .. ^0` adds another1 and is outside the usual consumer bounds.

## Data-structure example

```nim
import atcoder/fenwicktree
import atcoder/rangeutils
var tree = initFenwickTree[int](8)
for i in 0..<8:
  tree.add(i,i+1)
doAssert tree.sum(2..4) == 12
doAssert tree.sum(2..<5) == 12
doAssert tree.sum(2 .. ^1) == 33
doAssert tree.sum(^3 ..< 7) == 13
doAssert tree.sum(0 ..< ^0) == 36
```

The Nim APIs use a single range, such as `sum(l..<r)` or `prod(l..<r)`, rather
than the ACL C++ two-argument form. Check the consumer's signature: importing
rangeutils does not add backward-index overloads to every data structure.

## Boundary conditions

- The result is a half-open pair `[l,r)`. Empty half-open ranges give l=r.
- Normalization neither clamps endpoints nor checks consumer bounds.
- Out-of-range indices remain out-of-range integers.
- `0 ..< ^0` gives `[0,0)` for an empty container.
- A closed right endpoint is incremented internally. `high(int)` cannot be used
  as that endpoint; `high(int)-1` is the largest safe closed endpoint.
- Checked builds reject overflowing endpoint arithmetic; constant overflow may
  be rejected during compilation. Disabling checks does not make it valid.
- Satisfy the consumer's usual `0<=l<=r<=len` contract separately.

These APIs are templates. The current implementation refers to the range
expression twice, and to the container expression once per backward endpoint.
It does not establish an evaluation-once contract for side-effecting expressions.
Store such arguments in local variables first. This reference does not change
the existing evaluation behavior.

## Complexity

Forward and backward normalization take O(1) time and O(1) additional space,
assuming constant-time length/index expressions.

## Related libraries

- [Fenwick Tree](fenwicktree.html)
- [Segment Tree](segtree.html)
- [Lazy Segment Tree](lazysegtree.html)
- [Slice utilities](extra/other/sliceutils.html)
- [Range-query selection guide](guide/range_queries.html)

## Verification

`tests/test_rangeutils.nim` covers all four endpoint-type combinations, closed
and half-open forms, `^0`, empty containers/ranges, unclamped endpoints, the
largest safe closed endpoint and the Fenwick range API. The existing overflow
rejection fixtures are separate from valid-input runs. Consult the saved
compiler/backend/MM/check profile results for the exact tested scope.
