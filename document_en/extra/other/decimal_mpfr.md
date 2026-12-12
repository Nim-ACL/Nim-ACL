# Multiple-precision real and complex values with MPFR

Construct MPFR values for rounded real and complex arithmetic.

## Example

On macOS, the linker searches for installed MPFR and GMP. Supply a linker search path if the installation is outside the default paths. This was tested on Apple Silicon with all three Nim versions. Execution on Intel Mac, Linux, and Windows is unverified. Windows has an existing C generation error involving `clong`.

```nim
import atcoder/extra/other/decimal_mpfr

let x = newMpfr("1.5")
let y = newMpfr("2")
let result = x * y
doAssert result == 3.0
mpfr_clear(result)
mpfr_clear(y)
mpfr_clear(x)
```

## Contract and alternatives

`newMpfr` constructs real values from text or floats and `newCmpfr` combines real and imaginary parts. Rounding and precision follow the MPFR settings. Arbitrary precision still permits rounding error. Arithmetic cost depends on precision. See [Float128](../numeric/float128.html) for software fixed-width arithmetic.

High-precision reals require MPFR. For modular arithmetic, use a separate library. [Modint for modular arithmetic](../../modint.html)
