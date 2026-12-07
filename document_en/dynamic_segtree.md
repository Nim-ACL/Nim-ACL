# DynamicSegTree

Point updates and ordered range folds with **runtime operation callbacks**.
The length is fixed at construction. Here, dynamic describes the callbacks;
this is not a sparse tree that grows a coordinate domain.

<a id="runtime-segtree-example"></a>

## Minimal example

```nim
import atcoder/dynamic_segtree

proc add(a, b: int): int = a + b
proc zero(): int = 0
var st = initSegTree[int](@[1, 2, 3, 4, 5], add, zero)
doAssert st.prod(1..<4) == 9  # [1,4): 2+3+4
doAssert st.prod(1..3) == 9   # the same Slice
st.set(2, 10)
doAssert st.get(2) == 10
doAssert st.all_prod() == 22
doAssert st.prod(2..<2) == 0  # an empty range
```

## Import

```nim
import atcoder/dynamic_segtree
```

## Constructors

```nim
initSegTree[S](v: seq[S], op: proc(a, b: S): S, e: proc(): S)
initSegTree[S](n: int, op: proc(a, b: S): S, e: proc(): S)
```

Build from v or n identities. Require n>=0, associative op and two-sided
identity e. Construction and storage are O(max(1,n)), assuming constant-time
element copies and op/e. Keep the callbacks' algebraic meaning stable for the
lifetime of the tree.

## set

`st.set(p,x)` changes one value. Require 0<=p<n; O(log n).

## get

`st.get(p)` returns one value. Require 0<=p<n; O(1).

## prod

`st.prod(l..r)` folds a **closed** range; `st.prod(l..<r)` folds a **half-open**
range. Both work: Nim constructs the same Slice from `l..<r` and `l..(r-1)`.

- Closed range: 0<=l<=r<n.
- Half-open range: 0<=l<=r<=n. An empty range l=r returns e.
- The internal bound is 0<=p.a<=p.b+1<=n; O(log n).
- Folding preserves order. Commutativity is not required.
- This module takes `Slice[int]`. Do not assume every backward-index extension
  from another tree module is available here.

## all_prod

`st.all_prod()` returns the whole fold in O(1), including e when n=0.

## max_right / min_left

```nim
st.max_right(l: int, f: proc(s: S): bool): int
st.min_left(r: int, f: proc(s: S): bool): int
```

Find the largest r satisfying f for [l,r), or the smallest l for [l,r),
respectively. Endpoints lie in 0..n; O(log n). Require f(e())=true, deterministic
results for the same argument, and monotonicity when extending the range.
A sum bound on nonnegative values is an example; signed sums need not be monotone.

<a id="runtime-segtree-contracts"></a>

## Choosing a related tree

[SegTree](segtree.html) specifies its operations statically in the type.
This tree stores runtime callbacks. Relative performance depends on the value
type, callbacks and compiler. Compare [LazySegTree](lazysegtree.html) for range
updates and [Monoid SegTree](extra/structure/monoid_segtree.html) for algebraic
operation types. Existing APIs are retained.

When an operation such as string concatenation costs more than O(1), account
for that cost separately. Ownership and deep cloning of referenced payloads
remain the element operation's contract.
See the [range-query guide](guide/range_queries.html) and
[Point Add Range Sum](https://judge.yosupo.jp/problem/point_add_range_sum).
