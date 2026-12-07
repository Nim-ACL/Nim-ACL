# Segtree

It is the data structure for [monoids](https://en.wikipedia.org/wiki/Monoid) $(S, \cdot: S \times S \to S, e \in S)$, i.e., the algebraic structure that satisfies the following properties.

- associativity: $(a \cdot b) \cdot c$ = $a \cdot (b \cdot c)$ for all $a, b, c \in S$
- existence of the identity element: $a \cdot e$ = $e \cdot a$ = $a$ for all $a \in S$

Given an array $S$ of length $N$, it processes the following queries in $O(\log N)$ time (see [Appendix](./appendix.html) for further details).

- Updating an element
- Calculating the product of the elements of an interval

For simplicity, in this document, we assume that the oracles `op` and `e` work in constant time. If these oracles work in $O(T)$ time, each time complexity appear in this document is multipled by $O(T)$.

## Minimal Nim example

```nim
import atcoder/segtree
proc op(a, b: int): int = a + b
proc e(): int = 0
proc atMostTen(x: int): bool = x <= 10
var seg = initSegTree[int](@[1, 2, 3, 4], op, e)
seg[1] = 5
doAssert seg.prod(0 ..< 3) == 9
doAssert seg[1 .. ^1] == 12
doAssert seg.max_right(0, atMostTen) == 3
doAssert seg.min_left(4, atMostTen) == 2
doAssert seg.all_prod() == 13
```

## Constructor

```nim
var seg = initSegTree[S](n, op, e)
var fromValues = initSegTree[S](values, op, e)
type Tree = SegTreeType[S](op, e)
var another = Tree.init(values)
```

The following should be defined.

- The type `S`
- The binary operation `proc op(a, b: S): S`
- The identity element `proc e(): S`

For example, for Range Minimum Query, the definitions are as follows.

```nim
proc op(a, b: int): int = min(a, b)
proc e(): int = int.high
var seg = initSegTree[int](10, op, e)
```

- (1): It creates an array `a` of length `n`. All the elements are initialized to `e()`.
- (2): It creates an array `a` of length `n = values.len`, initialized to `values`.

See examples and [here](https://atcoder.jp/contests/practice2/editorial) for further details.

**@{keyword.constraints}**

- $0 \leq n \leq 10^8$

**@{keyword.complexity}**

- $O(n)$

## set

```nim
seg.set(p, x)
seg[p] = x
```

It assigns $x$ to `a[p]`.

**@{keyword.constraints}**

- $0 \leq p < n$

**@{keyword.complexity}**

- $O(\log n)$

## get

```nim
seg.get(p)
seg[p]
```

It returns `a[p]`.

**@{keyword.constraints}**

- $0 \leq p < n$

**@{keyword.complexity}**

- $O(1)$

## prod

```nim
seg.prod(l ..< r)
seg[l ..< r]
```

It returns `op(a[l], ..., a[r - 1])`, assuming the properties of the monoid. It returns `e()` if $l = r$.

**@{keyword.constraints}**

- $0 \leq l \leq r \leq n$

**@{keyword.complexity}**

- $O(\log n)$

## all_prod

```nim
seg.all_prod()
```

It returns `op(a[0], ..., a[n - 1])`, assuming the properties of the monoid. It returns `e()` if $n = 0$.

**@{keyword.complexity}**

- $O(1)$

## max_right

```nim
seg.max_right(l, predicate)
```

Pass a stable predicate `proc(x: S): bool` as the second argument. This Nim API has no C++ template-call spelling.

It returns an index `r` that satisfies both of the following.

- `r = l` or `f(op(a[l], a[l + 1], ..., a[r - 1])) = true`
- `r = n` or `f(op(a[l], a[l + 1], ..., a[r])) = false`

If `f` is monotone, this is the maximum `r` that satisfies `f(op(a[l], a[l + 1], ..., a[r - 1])) = true`.

**@{keyword.constraints}**

- if `f` is called with the same argument, it returns the same value, i.e., `f` has no side effect.
- `f(e()) = true`
- $0 \leq l \leq n$

**@{keyword.complexity}**

- $O(\log n)$

## min_left

```nim
seg.min_left(r, predicate)
```

Pass a stable predicate `proc(x: S): bool` as the second argument. This Nim API has no C++ template-call spelling.

It returns an index `l` that satisfies both of the following.

- `l = r` or `f(op(a[l], a[l + 1], ..., a[r - 1])) = true`
- `l = 0` or `f(op(a[l - 1], a[l], ..., a[r - 1])) = false`

If `f` is monotone, this is the minimum `l` that satisfies `f(op(a[l], a[l + 1], ..., a[r - 1])) = true`.

**@{keyword.constraints}**

- if `f` is called with the same argument, it returns the same value, i.e., `f` has no side effect.
- `f(e()) = true`
- $0 \leq r \leq n$

**@{keyword.complexity}**

- $O(\log n)$

## @{keyword.examples}

@{example.segtree_practice}

## Nim range and construction notes

Pass a Slice to prod/apply, not two C++ endpoint arguments. `l ..< r` is half-open; `l .. r` includes both endpoints. Backward indices are supported. Empty folds return e(). n must be nonnegative and the O(n) allocation must fit; a documented size range is not an allocation guarantee.

Monoid folds preserve operand order; commutativity is unnecessary. The existing facade from `atcoder/extra/structure/monoid_segtree` also supports `SumMonoid.initSegTree(values)` / `SumMonoid.initSegTree(n)`, with identity-filled leaves for the length factory. Native factories remain available. See the [selection guide](guide/range_queries.html).
