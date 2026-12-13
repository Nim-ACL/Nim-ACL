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

## Complex integer powers and principal square roots

Use `pown(z, n)` for nonnegative integer exponents. Exponent zero returns 1 + 0i and exponent one preserves the input component precisions in a separately owned result. For larger exponents, the multiplication uses the existing precision and rounding settings. `sqrt(z)` returns the principal root. On the negative real axis the sign of the imaginary zero selects the side of the branch cut.

```nim
import atcoder/extra/other/decimal_mpfr

let z = newCmpfr(itom(3), itom(-4))
let principalRoot = sqrt(z)
let squared = pown(principalRoot, 2)
doAssert system.`==`(mpfr_get_d(principalRoot.re, mpfr_rand), 2.0)
doAssert system.`==`(mpfr_get_d(principalRoot.im, mpfr_rand), -1.0)
doAssert system.`==`(mpfr_get_d(squared.re, mpfr_rand), 3.0)
doAssert system.`==`(mpfr_get_d(squared.im, mpfr_rand), -4.0)
for component in [squared.re, squared.im, principalRoot.re, principalRoot.im, z.re, z.im]:
  mpfr_clear(component)
```

## Real arctangent with two arguments

Use `arctan2(y, x)` to obtain the angle of the vector `(x, y)` from the positive real axis. The result follows the active MPFR precision and rounding settings. Release the returned MPFR value with `mpfr_clear`.

```nim
import atcoder/extra/other/decimal_mpfr

let y = itom(0)
let x = itom(1)
let angle = arctan2(y, x)
doAssert system.`==`(mpfr_get_d(angle, mpfr_rand), 0.0)
mpfr_clear(angle)
mpfr_clear(y)
mpfr_clear(x)
```

with_val takes an initialized MPFR value and a float, updates the receiver using its current precision and rounding policy, and returns an independently owned value at the same precision. Each owned value can be cleared independently with mpfr_clear.

## Example — with_val

```nim
import atcoder/extra/other/decimal_mpfr
var inputValue = newMpfr(0.0)
let ownedValue = inputValue.with_val(1.25)
doAssert ownedValue == 1.25 and inputValue == 1.25
mpfr_clear(ownedValue)
doAssert inputValue == 1.25
mpfr_clear(inputValue)
```
