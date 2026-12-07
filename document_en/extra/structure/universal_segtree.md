# UniversalSegTree

Choose ordinary, lazy, dual or beats-style segment-tree behavior with one family of constructors.

## Minimal example

```nim
import atcoder/extra/structure/universal_segtree
type SumLen = tuple[sum, len: int]
proc combine(a, b: SumLen): SumLen = (a.sum + b.sum, a.len + b.len)
proc empty(): SumLen = (0, 0)
proc shift(f: int, x: SumLen): SumLen = (x.sum + f * x.len, x.len)
proc compose(f, g: int): int = f + g
proc identity(): int = 0
var tree = initLazySegTree[SumLen, int](
  @[(sum: 2, len: 1), (sum: 3, len: 1)],
  combine, empty, shift, compose, identity)
tree.apply(0..<2, 10)
doAssert tree[0..<2].sum == 25
doAssert tree[^1].sum == 13
var dual = initDualSegTree[int](3, compose, identity)
dual.apply(1..<3, 7)
doAssert dual[0] == 0 and dual[2] == 7
```

## Selecting a constructor

| Constructor | Workload | Value/action types |
|---|---|---|
| `initSegTree[S](valuesOrLength, op, e)` | Point replacement and interval folds | S |
| `initDualSegTree[F](valuesOrLength, composition, id)` | Interval actions and point reads | F |
| `initLazySegTree[S,F](valuesOrLength, op, e, mapping, composition, id)` | Interval actions and interval folds | S, F |
| `initLazySegTree_with_p[S,F](..., p)` | Actions depending on relative position or length | S, F |
| `initSegTreeBeats[S,F](..., mapping, composition, id)` | Partially applicable aggregate actions | S, F |

The corresponding type factories are `SegTreeType`, `DualSegTreeType`, `LazySegTreeType`, `LazySegTreeWithPType` and `SegTreeBeatsType`. Constructors accept a seq or a nonnegative length. Ordinary/lazy leaves start with e(), while dual leaves start with id(). Initial actual segment lengths must be supplied in sum-length values rather than inferred from the identity.

## Operations and boundaries

Use a `var` tree for `get(p)`, `tree[p]`, `set(p,x)`, `tree[p]=x`, `prod(l..<r)` and `tree[l..<r]`; lazy reads may push pending actions. `apply(p,f)` and `apply(l..<r,f)` require an action type. `all_prod()` and range products require stored aggregate values and therefore do not apply to a dual-only tree. Its point read returns the composed action instead.

Indices are zero based, with `0 <= p < n` and `0 <= l <= r <= n`. RangeType also accepts closed slices and backward indices such as `^1`. An empty product is e(), and an empty range update does nothing. `max_right(l,g)`/`min_left(r,g)` require a deterministic monotone predicate with `g(e()) == true`.

## Algebra and advanced actions

The ordinary operation is associative with identity e(). Lazy mapping distributes over op and agrees with composition. `composition(f,g)` applies g first and f second. The example stores `(sum,len)` to make range addition valid for sums; adding a constant directly to a scalar sum is insufficient.

The p variant converts an action to a **relative** subinterval. Its `Slice[int]` argument uses Nim's inclusive endpoints; it is not an absolute global coordinate interval. Both initial decomposition and later propagation call p, so composition, mapping and re-restriction must agree. Start with ordinary lazy actions unless relative positions are essential.

Beats mapping returns `Option[S]`: some(newValue) accepts the whole node, while none(S) forces descent. Every reachable leaf must accept its action; returning none at a leaf violates an assertion. The user must prove a workload-specific amortized bound. A generic beats wrapper does not itself guarantee logarithmic updates.

## Complexity and alternatives

For ordinary/dual/lazy forms, construction and memory are O(n), updates/products/searches are O(log(n+1)), ordinary point reads and all_prod are O(1), and lazy/dual point reads are O(log(n+1)). These bounds assume constant-time operations and copies; p must also have constant cost for the same bound.

Prefer [SegTree](../../segtree.html) or [LazySegTree](../../lazysegtree.html) when their smaller API is sufficient. Use this module for dual trees, position-dependent actions or beats rather than duplicating those algorithms. The [range-query guide](../../guide/range_queries.html) compares the choices.

## Verification and practice

The example checks both interval sums and dual point reads. Library Checker's Point Add Range Sum and Range Affine Range Sum are related practice tasks. Local execution of the example is distinct from full random-oracle and online-judge qualification.
