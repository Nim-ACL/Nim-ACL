# DynamicLazySegTree

Range updates and ordered range folds with runtime operation and action callbacks.
The length is fixed at construction; this is not a sparse, growing-coordinate tree.

## Minimal example

Range addition and range sum. Store both sum and length, with length0 for the identity.

```nim
import atcoder/dynamic_lazysegtree
type Node = tuple[sum, len: int]
proc op(a, b: Node): Node = (a.sum+b.sum, a.len+b.len)
proc e(): Node = (0,0)
proc mapping(f: int, x: Node): Node = (x.sum+f*x.len, x.len)
proc composition(newer, older: int): int = newer+older
proc id(): int = 0
var st = init_lazy_segtree[Node,int](
  @[(1,1),(2,1),(3,1),(4,1),(5,1)], op,e,mapping,composition,id)
st.apply(1..<4, 10)
doAssert st.prod(0..<5).sum == 45
doAssert st.prod(1..3).sum == 39
doAssert st.get(2).sum == 13
doAssert st.prod(2..<2) == e()
```

## Import

```nim
import atcoder/dynamic_lazysegtree
```

## Constructors

```nim
init_lazy_segtree[S,F](v: seq[S], op: proc(a,b:S):S, e: proc():S,
  mapping: proc(f:F,x:S):S, composition: proc(f,g:F):F, id: proc():F)
init_lazy_segtree[S,F](n: int, op, e, mapping, composition, id)
```

S is the aggregate and F is the action. Build from v or n identities; require n>=0.
The length constructor creates `(0,0)` from e in this example, not n real leaves
with `(sum:0,len:1)`. Supply a length1 node for each real zero element, or set each point.

## set / get

`st.set(p,x)` and `st.get(p)` update/read one point, with `0<=p<n`; O(log n).
Keep the tree in a var: get also pushes deferred actions.

## prod

`st.prod(l..r)` is closed, and `st.prod(l..<r)` is half-open. Both work because
Nim constructs `l..(r-1)` from `l..<r`; no manual endpoint conversion is needed.
Require `0<=l<=r<=n` for the half-open form, or `0<=l<=r<n` for a nonempty
closed range. Empty ranges return e. Order is preserved; O(log n). Requires a var tree.

## apply

`st.apply(p,f)` updates one point. `st.apply(l..<r,f)` or `st.apply(l..r,f)`
updates a range with the bounds above. An empty range does nothing; O(log n).

## all_prod

`st.all_prod()` returns the whole fold in O(1), including e when n=0.

## max_right / min_left

`st.max_right(l,g)` finds the largest right endpoint of [l,r) satisfying g;
`st.min_left(r,g)` finds the smallest left endpoint. Endpoints are in 0..n.
Require g(e())=true, deterministic results and monotonicity under extension.
O(log n); both queries need a var tree.

## Contracts and complexity

- op is associative with identity e. `mapping(id(),x)=x`.
- mapping preserves op. The example also preserves an empty length0 aggregate; this is not an extra universal mapping(f,e)=e requirement.
- **composition(newer,older) applies older first, then newer.** Additive actions
  alone cannot reveal reversed composition; also test a noncommutative action such as affine maps.
- composition is associative with identity id. Keep the callbacks' meaning stable while using the tree.
- Construction and storage are O(max(1,n)), assuming constant-time copies and callbacks.
- The range API takes `Slice[int]`; do not assume backward-index extensions from another module.
- Exported update/push/all_apply use internal node indices. Prefer set/apply for ordinary use.

Use [LazySegTree](lazysegtree.html) for statically specified operations,
[Monoid SegTree](extra/structure/monoid_segtree.html) for operation types,
and the [range-query guide](guide/range_queries.html) to choose a structure.
See the [official ACL action contract](https://atcoder.github.io/ac-library/production/document_en/lazysegtree.html).
Practice: [Range Affine Range Sum](https://judge.yosupo.jp/problem/range_affine_range_sum).
