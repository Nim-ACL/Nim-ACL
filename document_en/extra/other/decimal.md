# Elementary functions for GMP multiple-precision numbers

Compute π, exponentials and trigonometric functions using GMP multiple-precision values.

## Blocked by the GMP binding

> The previous fixture lacked the required GMP binding. The current example uses the pinned binding and native GMP. On Apple Silicon the setup passed with Nim 1.6.20, 2.2.4 and 2.2.10 using refc and ORC. Intel Mac, Linux and Windows execution is unverified.

```nim
import atcoder/extra/other/[decimal, decimal_gmp]

Decimal.initPrec(160)
doAssert sin(newDecimal(0.0)) == newDecimal(0.0)
```

## Contract and alternatives

`calcPi`, `initPrec`, `exp`, `sin` and `cos` build on `decimal_gmp`. Set the precision before creating values and constants for an operation. Iterations stop when values cease changing or meet an internal threshold. Runtime depends on input, precision and the number of iterations. See [Decimal GMP](decimal_gmp.html) for arithmetic and precision management.

Set up the pinned binding with `bash tools/gmp-binding/prepare.sh /path/to/new-binding`. Compile source or Expander output with `--path:/path/to/new-binding/src` and the native library search paths. The existing `USE_GMP_HEADER` import path fails in the tested configuration. Formal performance is unmeasured.

Call `Decimal.initPrec` before the trigonometric functions that use π. The lower-level `setPrec` changes the GMP default precision only.
