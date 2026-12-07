# Monoid SegTree facade

Build ordinary and lazy segment trees from reusable monoid descriptions.

## Minimal example

The sum carries its segment length so a range addition acts on an aggregate correctly.

> **Nim version or configuration restriction** The v0.5.3 check failed with Nim 1.6.20. It ran with Nim 2.2.4, 2.2.10 (C++, ORC, checks enabled).

```nim
import atcoder/extra/structure/monoid_segtree
type SumLen = tuple[sum, len: int]
proc combine(a, b: SumLen): SumLen = (a.sum + b.sum, a.len + b.len)
proc empty(): SumLen = (0, 0)
proc plus(a, b: int): int = a + b
proc zero(): int = 0
proc shift(f: int, x: SumLen): SumLen = (x.sum + f * x.len, x.len)
useMonoid(Sum, SumLen, combine, empty)
useMonoid(Add, int, plus, zero)
useActionMonoid(AddToSum, Add, Sum, shift)
var plain = Sum.initSegTree(@[(sum: 2, len: 1), (sum: 3, len: 1)])
doAssert plain.prod(0..<2).sum == 5
var lazy = AddToSum.initLazySegTree(@[(sum: 2, len: 1), (sum: 3, len: 1)])
lazy.apply(0..<2, 10)
doAssert lazy.get(1).sum == 13
doAssert lazy.all_prod().sum == 25
var identities = Sum.initSegTree(2)
doAssert identities.prod(0..<2) == empty()
```

## Recommended API

`M.initSegTree(values)` and `initSegTree(M, values)` are equivalent constructor forms. Passing a nonnegative length instead fills every leaf with `M.e()`, not `default(S)`. This matters for minima, whose identity is often a large sentinel. A sum-length monoid's identity has length zero; construct actual array elements with length one when range additions must count them.

`A.initLazySegTree(values)` or `initLazySegTree(A, values)` builds the lazy version. `useActionMonoid(A, FMonoid, SMonoid, mapping)` puts the action before the value monoid. The existing `useActedMonoid(A, SMonoid, FMonoid, mapping)` retains the opposite parameter order.

The module exports the monoid factories and the existing ordinary/lazy tree APIs. Use `set(p,x)`, `get(p)`, `prod(l..<r)`, `all_prod()`, and lazy `apply(l..<r,f)`. These are the core operations; the facade adds type-directed construction rather than another tree algorithm. Existing callback constructors remain available through `atcoder/segtree` and `atcoder/lazysegtree`.

## Contracts and cost

`op` must be associative and `e()` a two-sided identity. Lazy mapping must distribute over aggregation, preserve the identity action, and agree with composition. `F.op(f,g)` means apply g first and f second. Scalar addition alone is not a valid range-add action on scalar sums; use the sum-length example. Commutativity is unnecessary for a one-dimensional tree.

Indices are zero based. Require `0 <= p < n` and `0 <= l <= r <= n`. Empty products return the identity, and a length-zero tree is permitted. RangeType supports half-open and closed Nim slices; prefer `l..<r` for ACL-style intervals.

Construction takes O(n) time and space. Set/prod take O(log(n+1)); ordinary get and all_prod take O(1), lazy get/apply take O(log(n+1)). These bounds assume constant-time algebra operations and value copies. Laws are the caller's responsibility, not compiler proofs.

## Compatibility and alternatives

The example was compiled and run with Nim 2.2.4 and 2.2.10. Nim 1.6.20 has an inherited overload ambiguity while importing the unchanged Monoid module; this facade shares that limitation. See the [compatibility guide](../../guide/version_compatibility.html).

Use the callback core for a single concise operation, descriptors when reusing algebra across structures, and [UniversalSegTree](universal_segtree.html) for dual trees, relative-position actions or beats. The facade delegates to existing core implementations; it does not merge their storage or change their complexity.

[Choosing range-query structures](../../guide/range_queries.html) · [Monoid design](../monoid/monoid.html)

## Verification and practice

Repository contract tests cover descriptor-first/UFCS construction, non-default identities, noncommutative affine actions, legacy factories and RangeType. The official [Library Checker](https://judge.yosupo.jp/) Point Add Range Sum and Range Affine Range Sum tasks are suitable practice; this reference's local examples are not an online-judge submission certificate.
