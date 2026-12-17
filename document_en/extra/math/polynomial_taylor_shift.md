# Polynomial Taylor shift

> This example does not match the expected result with Nim 1.6.20 and ORC. Use Nim 2.2.

Compute the coefficients of f(x+c) from the coefficients of f.

## Minimal example

> **Nim version or configuration restriction** The v0.5.3 check failed with Nim 1.6.20. It ran with Nim 2.2.4, 2.2.10 (C++, ORC, checks enabled).

```nim
import atcoder/modint
import atcoder/extra/math/[ntt, formal_power_series]
type Mint = modint998244353
import atcoder/extra/math/polynomial_taylor_shift
let f = initFormalPowerSeries[Mint](@[1, 2, 3])
let shifted = f.taylor_shift(Mint.init(2))
doAssert shifted == initFormalPowerSeries[Mint](@[17, 14, 3])
doAssert f == initFormalPowerSeries[Mint](@[1, 2, 3])
```

## Recommended API

`f.taylor_shift(c)` / `taylor_shift(f,c)` preserves the input length n. Pass c in the coefficient type. The example shifts 1+2x+3x² by 2 to obtain 17+14x+3x².

## Preconditions and limitations

This reuses FormalPowerSeries, the convolution backend and factorial caches. Prime-modulus Modint is the intended example; factorials through(n-1)! must be invertible, normally n<=mod. This does not imply support for arbitrary integer rings or floating types. Backend length/modulus limits still apply. Input coefficients are preserved.

Empty input returns an empty sequence. When computing the shift, each intermediate result is available before the previous sequence is released. This preserves the result on Nim 1.6.20 with ORC. The convolution and factorial requirements above still apply.

## Complexity and choosing an alternative

O(M(n)) time and O(n) working space, excluding factorial-cache growth. M is the backend multiplication cost. The factorial cache retains its own storage.

[Convolution/FPS/recurrence guide](../../guide/polynomials.html) · [Verification-problem mapping](../../guide/library_checker_coverage.html)
