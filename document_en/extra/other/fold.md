# Order-preserving associative fold

Import `atcoder/extra/other/fold_operators` for direct operators and the array helpers. The original `atcoder/extra/other/fold` still provides the typed procedure and `foldStaircaseSum`.

`foldAssociative(items, op)` reduces a sequence or fixed-size array as an `openArray[T]` and returns `T`. Pass an associative operator or `proc(a, b: T): T`. The existing two-argument form returns `default(T)` for an empty input. `foldAssociative(items, op, identity)` returns the supplied identity for empty input. A singleton is returned without invoking the operation. Nim treats `fold_associative` as the same identifier.

`allProd(items)` and `allSum(items)` perform balanced multiplication and addition. An empty input uses the visible `one(T)` or `zero(T)`. It raises `ValueError` when no provider is available. Use `allProd(items, identity)` or `allSum(items, identity)` to supply an identity explicitly, for example when matrix dimensions determine the identity. Nonempty inputs need no identity. A segment tree's `tree.allProd()` returns the stored aggregate of its registered operation in O(1).

Each round combines adjacent ranges left to right and carries an unpaired tail forward. Five elements are grouped as `((A op B) op (C op D)) op E`. Associativity is required. Floating-point rounding can give a different result from a sequential fold. Side effects can occur in a different order. References still share their referents, so use an operation that leaves referred-to values intact when the caller needs their original state.

For n elements the implementation runs n−1 operations with O(log n) dependency depth, a working copy, and O(n) extra storage. The elapsed cost depends on the size of intermediate results. When multiplying polynomials of similar degrees by NTT, degrees grow in balanced rounds. A size-aware split of adjacent ranges can help with very uneven degrees. Use a subproduct tree when intermediate products will be reused.

~~~nim
import atcoder/extra/other/fold_operators

let values = @[2, 3, 5]
doAssert values.allProd() == foldAssociative(values, `*`)
doAssert allSum(values) == 10
doAssert @["A", "B", "C"].foldAssociative(`&`) == "ABC"
doAssert allProd(newSeq[int](), 1) == 1
doAssert foldAssociative(newSeq[string](), `&`, "") == ""
~~~
