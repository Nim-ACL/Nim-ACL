# Elementary functions for GMP multiple-precision numbers

Compute π, exponentials and trigonometric functions using GMP multiple-precision values.

## Blocked by the GMP binding

> **External dependency or environment requirement** Requires GMP and its Nim bindings. No successful run is recorded for any of the three versions.

```nim
import atcoder/extra/other/[decimal, decimal_gmp]

setPrec(160)
doAssert sin(newDecimal(0.0)) == newDecimal(0.0)
```

## Contract and alternatives

`calcPi`, `initPrec`, `exp`, `sin` and `cos` build on `decimal_gmp`. Set the precision before creating values and constants for an operation. Iterations stop when values cease changing or meet an internal threshold. Runtime depends on input, precision and the number of iterations. The Nim GMP binding was unavailable on all three test profiles, so numerical results remain unverified. See [Decimal GMP](decimal_gmp.html) for arithmetic and precision management.
