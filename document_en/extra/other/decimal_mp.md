# Elementary functions over nim-decimal

Add π and trigonometric functions to a multiple-precision decimal type.

## Example requiring nim-decimal

> **External dependency or environment requirement** Requires nim-decimal at the path hard-coded by the legacy implementation. No successful run is recorded for any of the three versions.

```nim
import atcoder/extra/other/decimal_mp

doAssert sin(0.toDecimal) == 0.toDecimal
```

## Contract and alternatives

This legacy module loads nim-decimal from fixed paths under the home directory. Use `toDecimal` for values, `initPrec` for precision, and `sin` or `cos` for trigonometry. Iteration and cost depend on precision and arguments. Those paths were unavailable on all three tested versions. Its coefficient type differs from [Decimal GMP](decimal_gmp.html), which uses a binary format.
