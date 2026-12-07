# Multiple-precision real and complex values with MPFR

Construct MPFR values for rounded real and complex arithmetic.

## Linking limitation reproducer

> **External dependency or environment requirement** Requires MPFR and its Nim bindings. No successful run is recorded for any of the three versions.

```nim
import atcoder/extra/other/decimal_mpfr

let x = newMpfr("1.5")
let y = newMpfr("2")
doAssert x * y == newMpfr("3")
```

## Contract and alternatives

`newMpfr` constructs real values from text or floats and `newCmpfr` combines real and imaginary parts. Rounding and precision follow the MPFR settings. Arbitrary precision still permits rounding error. Arithmetic cost depends on precision. The current linker flags include an absolute Linux x86-64 library path, so linking failed on all three macOS profiles. See [Float128](../numeric/float128.html) for software fixed-width arithmetic.

High-precision reals require MPFR. For modular arithmetic, use a separate library. [Modint for modular arithmetic](../../modint.html)
