# Choosing range query structures

## Choose by task

| Task | Library | Conditions |
|---|---|---|
| Point add, range sum | [Fenwick Tree](../fenwicktree.html) | A commutative additive group; range subtraction requires inverses. |
| Point assignment, range aggregation | [Segment Tree](../segtree.html) | Associativity and identity. Noncommutative products retain order. |
| Range update, range aggregation | [Lazy Segment Tree](../lazysegtree.html) | Check action composition order and mapping laws. |
| Static idempotent aggregation | [Sparse Table](../extra/structure/sparse_table.html) | For operations such as min/max that tolerate overlapping blocks. |
| Static general aggregation | [Disjoint Sparse Table](../extra/structure/disjoint_sparse_table.html) | Idempotence is not required. |
| Fold a moving window | [SWAG](../extra/structure/sliding_window_aggregation.html) | Append at the back and remove from the front. |
| Dense 2D point updates | [DenseSegTree2D](../extra/structure/dense_segtree_2d.html) | The 2D implementation requires a commutative monoid. |
| Sparse 2D point add, rectangle sum | [CompressedFenwickTree2D](../extra/structure/compressed_fenwicktree_2d.html) | Register update coordinates before construction. |
| 2D rectangle add, point query | [CompressedDualFenwickTree2D](../extra/structure/compressed_dual_fenwicktree_2d.html) | A commutative group; register update rectangles first. |

## Choose by how the data changes

- For static sums, use prefix sums. Add point increments with Fenwick Tree’s `add(i, delta)`, and query with `sum(l ..< r)`.
- Use Segment Tree’s `set` and `prod` for point replacement or a fold without inverses. For range updates, use Lazy Segment Tree and define how an action affects an aggregate and how actions compose.
- Use Sparse Table’s `prod(l ..< r)` for static minima. For a static associative operation without idempotence, use Disjoint Sparse Table’s `prod(l, r)`. Both exclude the right endpoint.
- If a window only grows at the back and shrinks at the front, use SWAG’s `push`, `pop` and `fold_all`. Choose a segment tree or a static table if successive queries can jump to arbitrary ranges.

The example applies point increments to a range-sum structure, then folds a sliding window in order. Concatenation catches direction errors because string order matters. Runtime also depends on the amount of text concatenated.

```nim
import atcoder/fenwicktree
import atcoder/extra/structure/sliding_window_aggregation

var tree = initFenwickTree[int](4)
tree.add(1,3)
tree.add(3,5)
doAssert tree.sum(1 ..< 3) == 3
doAssert tree.sum(1 ..< 4) == 8

proc concat(a,b: string): string = a & b
proc emptyText(): string = ""
var window = initSlidingWindowAggregation(concat, emptyText)
window.push("ab")
window.push("c")
doAssert window.fold_all() == "abc"
window.pop()
window.push("d")
doAssert window.fold_all() == "cd"
```

## Preconditions and tradeoffs

Indices start at zero. Nim-ACL Segment Tree and Lazy Segment Tree take a half-open Slice such as `prod(l ..< r)`. Check the individual contracts for inclusive `l .. r` and end-relative indices. Assignment does not universally mean persistence or a deep copy.

For static sums, start with prefix sums. If entries receive point additions, use a Fenwick Tree. A Segment Tree handles replacements and preserves the order of operations such as matrix products. For a fixed input, a Sparse Table handles minima and similar idempotent operations and a Disjoint Sparse Table handles general monoid folds. Both take a constant number of operations per query after preprocessing. For a window that changes by pushing at the back and popping at the front, SWAG takes amortized O(1) operations. Use a Lazy Segment Tree for range updates when you can define both the effect on an aggregate and the composition of two updates.

## Examples and detailed contracts

Follow the references above for minimal examples, type parameters and complexity.

[Library index](../index.html)

[Cardinality constraints and an Alien Trick example](penalty_dp.html)

## Design an action: range affine transformation and sum

[AtCoder practice2 K](https://atcoder.jp/contests/practice2/tasks/practice2_k)
combines element updates `x -> a*x+b` with range sums. S stores both the sum
and element count because adding b to a whole range contributes `b*len`.

```nim
import atcoder/[lazysegtree, modint]

type
  Mint = modint998244353
  S = tuple[sum: Mint, len: int]
  F = tuple[a, b: Mint]
proc op(x, y: S): S = (x.sum + y.sum, x.len + y.len)
proc e(): S = (Mint(0), 0)
proc mapping(f: F, x: S): S = (f.a * x.sum + f.b * Mint(x.len), x.len)
proc composition(newer, older: F): F =
  (newer.a * older.a, newer.a * older.b + newer.b)
proc id(): F = (Mint(1), Mint(0))

var tree = initLazySegTree[S, F](
  @[(Mint(1), 1), (Mint(2), 1), (Mint(3), 1), (Mint(4), 1)],
  op, e, mapping, composition, id)
tree.apply(1 ..< 4, (Mint(2), Mint(1)))
doAssert tree.prod(0 ..< 4).sum == Mint(22)
tree.apply(2 ..< 4, (Mint(3), Mint(4)))
doAssert tree.prod(0 ..< 4).sum == Mint(62)
doAssert tree.prod(2 ..< 2) == e()
```

`composition(newer, older)` applies the old action first, then the new one.
Here `2*x+1` followed by `3*x+4` gives `6*x+7`; reversing them gives `6*x+9`.
Use noncommuting actions to check the order. In addition to the S monoid and
F composition/identity, require
`mapping(f, op(x,y)) == op(mapping(f,x), mapping(f,y))`.
An a=0 assignment is valid too; action inverses are unnecessary.

Construction costs O(N), updates/queries O(log N), and storage O(N), assuming
constant-time coefficient operations. `tests/documentation/range_affine_sum.nim`
adds32 updates and480 direct-array query checks to the same example. These
are local usage checks, not online AC or a declaration that all Monoid/2D
APIs work on Nim1.6.
