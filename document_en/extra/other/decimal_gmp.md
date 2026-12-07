# Arbitrary-precision floating point with GMP

Choose a bit precision and perform arithmetic on GMP mpf values.

## Example requiring GMP

> **External dependency or environment requirement** Requires GMP and its Nim bindings. No successful run is recorded for any of the three versions.

```nim
import atcoder/extra/other/decimal_gmp

setPrec(160)
let a = newDecimal(3.0)
let b = newDecimal(2.0)
doAssert a / b == newDecimal(1.5)
```

## Contract and alternatives

`setPrec` changes the default precision of later values, `newDecimal` converts from float, and `clone` makes an independent value. Starting from a float retains its earlier rounding. Arithmetic complexity depends on GMP precision and operation. Avoid explicitly releasing a GC-managed value through the low-level finalizer. A Nim GMP binding and native library are required. See [Float128](../numeric/float128.html) for a fixed precision.
