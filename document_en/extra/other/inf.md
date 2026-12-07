# Infinity sentinels and saturating arithmetic

Represent unreachable states in shortest paths or DP and print sentinel values.

## Minimal example

```nim
import atcoder/extra/other/inf
let unreachable = int.inf
doAssert unreachable == int.high div 2
doAssert unreachable.isInf
doAssert (unreachable - 2 +! 5) == unreachable
doAssert (unreachable *! 2) == unreachable
doAssert 12.infRepr == "12"
```

## Contracts

`T.inf` / `∞(T)` are `T.high div 2` for integers and IEEE infinity for floating-point types. `x.isInf` tests `x >= T.inf`, not negative infinity. `infRepr` prints values at least the positive sentinel as `inf`, and signed values at most its negative as `-inf`. Sequence/array formatting also needs `join` from `std/strutils` available at the call site.

`+!` and `-!` first perform ordinary addition/subtraction, then clamp to `[-T.inf,T.inf]`. They do **not** make an overflowing intermediate operation safe. Multiplication `*!` uses magnitudes and division, but `abs(T.low)` is not representable. Prefer signed integer inputs whose required intermediates fit. These routines are not a general checked-arithmetic API for every integer type and extreme value.

Scalar operations take O(1); formatting is proportional to the number of elements and output length. Ensure all finite problem values stay below the sentinel. Use `high(T)` for the actual type limit and explicit checked arithmetic when intermediate representability must be validated.

## Repeated expression evaluation

infRepr is a template without a once-only evaluation guarantee. A side-effectful expression returning a finite signed integer was evaluated three times by the positive/negative sentinel checks and formatting. Bind such expressions to let before passing them to infRepr/debug. The count also depends on type and value branches.
