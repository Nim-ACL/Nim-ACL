# Estimate a small fraction from a residue

Render a small candidate fraction that agrees with a modular integer. This helps inspect an intermediate result during debugging.

## Minimal example

```nim
import atcoder/modint
import atcoder/extra/math/estimate_modint_frac

type Mint = modint998244353
doAssert estimate(Mint(2) / Mint(3)) == "2/3"
doAssert estimate(Mint(0)) == "0/1"
```

## API and requirements

For modulus p, `estimate(x)` tries denominators d from 1 to floor(√p). It returns the first `"numerator/denominator"` whose nonnegative residue of `x*d` is at most floor(√p), or `"(estimation failed)"` if none is found. It performs O(√p) modular operations with constant workspace.

A prime modulus makes every enumerated denominator invertible. The procedure does not recover a unique original rational number or a signed numerator, and it does not check invertibility under composite moduli. For calculations on residues, use the ordinary [Modint](../../modint.html) operations.
