# Multipoint evaluation by remainder tree

Evaluate one polynomial at several points and return values in input-point order.

## Minimal example

```nim
import atcoder/modint
import atcoder/extra/math/[ntt, formal_power_series]
type Mint = modint998244353
import atcoder/extra/math/multipoint_evaluation
let f = initFormalPowerSeries[Mint](@[1, 2, 3])
let xs = initFormalPowerSeries[Mint](@[0, 1, 2, 1])
doAssert f.multipointEvaluation(xs) == initFormalPowerSeries[Mint](@[1, 6, 17, 6])
```

## Recommended API

Use `f.multipointEvaluation(xs)` / `multipointEvaluation(f,xs)`. Repeated points produce repeated values. Unlike interpolation, evaluation does not require distinct points.

## Preconditions and limitations

Types are FormalPowerSeries[T] and seq[T]. The example uses nonempty coefficients and points over Modint, explicitly importing NTT and FPS. Product-tree and remainder operations require their division/backend contracts. Empty/zero-polynomial combinations must not be certified independently of known FPS constant-division/empty-remainder boundaries.

## Complexity and choosing an alternative

With fast polynomial operations, a conservative bound for degree d and m points is O(M(d+m) log(d+m)) time, with O(m log m) coefficients in the product tree. Repeated Horner evaluation via eval is often simpler for a few points.

[Convolution/FPS/recurrence guide](../../guide/polynomials.html) · [Verification-problem mapping](../../guide/library_checker_coverage.html)
