# Arbitrary-precision floating point with GMP

Choose a bit precision and perform arithmetic on GMP mpf values.

## Example requiring GMP

> The previous fixture lacked the required GMP binding. The current example uses the pinned binding and native GMP. On Apple Silicon the setup passed with Nim 1.6.20, 2.2.4 and 2.2.10 using refc and ORC. Intel Mac, Linux and Windows execution is unverified.

```nim
import atcoder/extra/other/decimal_gmp

setPrec(160)
let a = newDecimal(3.0)
let b = newDecimal(2.0)
doAssert a / b == newDecimal(1.5)
```

## Contract and alternatives

`setPrec` changes the default precision of later values, `newDecimal` converts from float, and `clone` makes an independent value. Starting from a float retains its earlier rounding. Arithmetic complexity depends on GMP precision and operation. Avoid explicitly releasing a GC-managed value through the low-level finalizer. A Nim GMP binding and native library are required. See [Float128](../numeric/float128.html) for a fixed precision.

Assignment shares the same reference. Use `clone` for an independent value with the same precision. After explicit `finalizeDecimal`, reinitialize or discard cleared values before using them through any alias.

Set up the pinned binding with `bash tools/gmp-binding/prepare.sh /path/to/new-binding`. Compile source or Expander output with `--path:/path/to/new-binding/src` and the native library search paths. The existing `USE_GMP_HEADER` import path fails in the tested configuration. Formal performance is unmeasured.
