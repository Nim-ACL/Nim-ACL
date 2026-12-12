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

## Adding or subtracting a real scalar

A real scalar changes only the real part. Binary sums and differences own a separate imaginary component at its input precision. The assignment forms update only the real component in place. An existing implicit converter can affect unrelated comparisons after import. To compare native values explicitly, use a qualified `system` operator.

```nim
import atcoder/extra/other/decimal_mpfr
var original = newCmpfr(itom(3), itom(4))
let summed = original + 2.0
original -= 1.0
doAssert system.`==`(mpfr_get_d(summed.re, mpfr_rand), 5.0)
doAssert system.`==`(mpfr_get_d(summed.im, mpfr_rand), 4.0)
doAssert system.`==`(mpfr_get_d(original.re, mpfr_rand), 2.0)
doAssert system.`==`(mpfr_get_d(original.im, mpfr_rand), 4.0)
for component in [summed.re, summed.im, original.re, original.im]:
  mpfr_clear(component)
```
