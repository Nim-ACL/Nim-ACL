# LongDouble

Import `atcoder/extra/numeric/long_double` for 80-bit extended precision with a 64-bit significand. Decimal input and the `'ld` suffix round directly from text. The default decimal output uses up to 21 significant digits. `formatDecimal` lets you select the number of significant digits and `formatFixed` takes the number of fractional digits.

Linux AMD64 with an extended-precision C ABI uses the native path. The software implementation requires a compiler with 128-bit integers. Use `-d:longDoubleSoftware` to select it on Linux AMD64. Ordinary use requires no extra numerical libraries. The software decimal parser accepts up to 128 significant digits. Basic arithmetic uses round-to-nearest with ties to even. NaN payloads and floating-point exception flags are outside the API contract.

```nim
import atcoder/extra/numeric/long_double
let x = 1.000000000000000001'ld
echo formatFixed(sqrt(x), 21)
```
