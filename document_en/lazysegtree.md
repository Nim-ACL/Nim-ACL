# Lazy Segtree

It is the data structure for the pair of a [monoid](https://en.wikipedia.org/wiki/Monoid) $(S, \cdot: S \times S \to S, e \in S)$ and a set $F$ of $S \to S$ mappings that satisfies the following properties.

- $F$ contains the identity map $\mathrm{id}$, where the identity map is the map that satisfies $\mathrm{id}(x) = x$ for all $x \in S$.
- $F$ is closed under composition, i.e., $f \circ g \in F$ holds for all $f, g \in F$.
- $f(x \cdot y) = f(x) \cdot f(y)$ holds for all $f \in F$ and $x, y \in S$.

Given an array $S$ of length $N$, it processes the following queries in $O(\log N)$ time (see [Appendix](./appendix.html) for further details).

- Acting the map $f\in F$ (cf. $x = f(x)$) on all the elements of an interval
- Calculating the product of the elements of an interval

For simplicity, in this document, we assume that the oracles `op`, `e`, `mapping`, `composition`, and `id` work in constant time. If these oracles work in $O(T)$ time, each time complexity appear in this document is multipled by $O(T)$.

## Minimal Nim example

```nim
import atcoder/lazysegtree
type Node = tuple[sum, len: int]
proc op(a, b: Node): Node = (a.sum + b.sum, a.len + b.len)
proc e(): Node = (0, 0)
proc mapping(f: int, x: Node): Node = (x.sum + f * x.len, x.len)
proc composition(newer, older: int): int = newer + older
proc identity(): int = 0
var seg = initLazySegTree[Node, int](
  @[(sum: 1, len: 1), (sum: 2, len: 1), (sum: 3, len: 1)],
  op, e, mapping, composition, identity)
seg.apply(0 ..< 2, 5)
doAssert seg[1].sum == 7
doAssert seg.prod(0 ..< 3).sum == 16
seg[2] = (sum: 10, len: 1)
doAssert seg.all_prod().sum == 23
```

## Constructor

```nim
var seg = initLazySegTree[S, F](n, op, e, mapping, composition, id)
var fromValues = initLazySegTree[S, F](values, op, e, mapping, composition, id)
type Tree = LazySegTreeType[S, F](op, e, mapping, composition, id)
```

The following should be defined.

- The type `S` of the monoid
- The binary operation `proc op(a, b: S): S`
- The function `proc e(): S` that returns $e$
- The type `F` of the map
- The function `proc mapping(f: F, x: S): S` that returns $f(x)$
- The function `proc composition(f, g: F): F` that returns $f \circ g$
- The function `proc id(): F` that returns $\mathrm{id}$

See examples and [here](https://atcoder.jp/contests/practice2/editorial) for further details.

- (1): It creates an array `a` of length `n`. All the elements are initialized to `e()`.
- (2): It creates an array `a` of length `n = values.len`, initialized to `values`.

**@{keyword.constraints}**

- $0 \leq n \leq 10^8$

**@{keyword.complexity}**

- $O(n)$

## set

```nim
seg.set(p, x)
seg[p] = x
```

`a[p] = x`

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

- $O(\log n)$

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

## apply

```nim
seg.apply(p, f)
seg.apply(l ..< r, f)
```

- (1) It applies `a[p] = f(a[p])`.
- (2) It applies `a[i] = f(a[i])` for all `i = l..r-1`.

**@{keyword.constraints}**

- (1) $0 \leq p < n$
- (2) $0 \leq l \leq r \leq n$

**@{keyword.complexity}**

- $O(\log n)$

## max_right

```nim
seg.max_right(l, predicate)
```

Pass a stable predicate `proc(x: S): bool` as the second argument. This Nim API has no C++ template-call spelling.

It returns an index `r` that satisfies both of the followings.

- `r = l` or `g(op(a[l], a[l + 1], ..., a[r - 1])) = true`
- `r = n` or `g(op(a[l], a[l + 1], ..., a[r])) = false`

If `g` is monotone, this is the maximum `r` that satisfies `g(op(a[l], a[l + 1], ..., a[r - 1])) = true`.

**@{keyword.constraints}**

- if `g` is called with the same argument, it returns the same value, i.e., `g` has no side effect.
- `g(e()) = true`
- $0 \leq l \leq n$

**@{keyword.complexity}**

- $O(\log n)$

## min_left

```nim
seg.min_left(r, predicate)
```

Pass a stable predicate `proc(x: S): bool` as the second argument. This Nim API has no C++ template-call spelling.

It returns an index `l` that satisfies both of the following.

- `l = r` or `g(op(a[l], a[l + 1], ..., a[r - 1])) = true`
- `l = 0` or `g(op(a[l - 1], a[l], ..., a[r - 1])) = false`

If `g` is monotone, this is the minimum `l` that satisfies `g(op(a[l], a[l + 1], ..., a[r - 1])) = true`.

**@{keyword.constraints}**

- if `g` is called with the same argument, it returns the same value, i.e., `g` has no side effect.
- `g(e()) = true`
- $0 \leq r \leq n$

**@{keyword.complexity}**

- $O(\log n)$

## @{keyword.examples}

@{example.lazyseg_practice1}

@{example.lazyseg_practice2}

## Nim range and construction notes

Pass a Slice to prod/apply, not two C++ endpoint arguments. `l ..< r` is half-open; `l .. r` includes both endpoints. Backward indices are supported. Empty folds return e(). n must be nonnegative and the O(n) allocation must fit; a documented size range is not an allocation guarantee.

Composition is **newer after older**: `composition(f,g)` represents f(g(x)). Queries such as get/prod push pending actions and require a mutable tree. Length construction initializes every leaf with e(); when S contains a segment length, construct explicit `(sum:0,len:1)` leaves if actual zero-valued elements are intended. The algebraic mapping/distribution conditions above are essential.

The existing ActionMonoid facade is available from `atcoder/extra/structure/monoid_segtree`: `Action.initLazySegTree(values)`. `useActionMonoid(Name,F,S,mapping)` lists the action monoid first; legacy `useActedMonoid(Name,S,F,mapping)` and native callback factories remain available. See the [selection guide](guide/range_queries.html).

## Debug node observation limit

<!-- NIM_ACL_TUNING_PARAMETER: maxNodes -->

- **Meaning**: `maxNodes` bounds the observed physical node index in the opt-in Lazy Segment Tree tracer. The same value is passed to its low-level observation scope.
- **Correctness**: this does not alter tree capacity or the operation range. Value formatting and copying must be free of side effects when observation is enabled.
- **Too small**: internal updates outside the observed range are omitted.
- **Too large**: observation time and memory increase. The actual tree size and the trace event limit also apply.
- **Default**: it is supplied explicitly when tracing. Normal LazySegTree usage does not require it.

See [local operation tracing](./extra/debug/lazy_trace.html).
