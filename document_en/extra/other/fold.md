# Balanced associative folds

Reduce adjacent values using a balanced grouping, or sum all nonempty prefix products.

## Minimal example

```nim
import atcoder/extra/other/fold
proc add(a, b: int): int = a + b
proc mul(a, b: int): int = a * b
doAssert fold_associative(@[2, 3, 4], mul) == 24
doAssert fold_staircase_sum(@[2, 3, 4], add, mul) == 32
# 2 + 2*3 + 2*3*4
```

## Contracts and cost

`fold_associative(v,f)` preserves operand order but changes grouping. The operation must be associative; commutativity is unnecessary. Floating-point rounding can differ from a left fold.

`fold_staircase_sum(v,sum,prod)` computes the sum of all nonempty prefix products by divide and conquer. Associative addition and multiplication and distributivity are required. Operand order is preserved. Balanced grouping can be useful when combining variable-size polynomials.

Both return `default(T)` for an empty input. No identity is supplied by the caller, so verify that this default is suitable. Callbacks must not destructively modify their operands; no deep clone of reference elements is performed.

There are O(n) callback calls. The first routine uses an O(n) working sequence; the staircase routine uses O(log n) recursion space, assuming unit-cost operations and copies of T. Use standard sequtils when an ordinary left fold is sufficient.

See [operator-based balanced folds](fold_operators.html) for direct operators and the array helpers `allProd` and `allSum`.
