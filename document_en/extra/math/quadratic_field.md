# Quadratic extension elements (Quadratic Field)

Represent a+b√d as a pair of modular coefficients and reduce (√d)² to d during arithmetic. All operations stay in the coefficient type.

## Minimal example

> **Nim version or configuration restriction** The v0.5.3 check failed with Nim 1.6.20. It ran with Nim 2.2.4, 2.2.10 (C++, ORC, checks enabled).

```nim
import atcoder/modint
import atcoder/extra/math/quadratic_field

type
  Mint = modint998244353
  E = QF[Mint, 3]

let r = E.init(0, 1)
let x = E.init(2, 1)
doAssert (r * r).a == Mint(3)
doAssert (r * r).b == Mint(0)
let unit = x * x.inv()
doAssert unit.a == Mint(1) and unit.b == Mint(0)

let c = Mint.init(4)
let sum = x + c
let diff = c - x
doAssert sum.a == Mint.init(6) and sum.b == Mint.init(1)
doAssert diff.a == Mint.init(2) and diff.b == Mint.init(-1)
```

## Usage and requirements

In `QF[T,d]`, T is the coefficient type and d is a compile-time integer. Construct a value with `E.init(a,b)` and read its coefficients through the public fields `a` and `b`. Addition, subtraction, and multiplication use operations on the coefficient type. Inversion and division require the norm a²−db² to be invertible.

For a modular field, a nonsquare d gives a quadratic extension field. The module does not check this property. If d is a square, a nonzero element can have no inverse. Use a nonnegative exponent with `pow`. Addition, subtraction, and multiplication use a constant number of coefficient operations. Inversion requires a coefficient inverse, and powering uses logarithmically many multiplications in the exponent.

Addition, subtraction, multiplication, and division accept a value of the coefficient type on either side. Division requires the denominator to be invertible.

When used with Modint, plain/embed expansion can encounter a pre-existing `get_pow2_root` declaration collision. Ordinary imports and bundle expansion preserve the module boundaries in this case.

See [FFT](fft.html) for approximate real convolution and [NTT](ntt.html) for ordinary modular coefficient sequences.

The current typed constructor works on Nim 1.6.20. Transform backends on Nim 1.x can use `get_pow2_root_typed(E)` to resolve the root for the extension type.

### Coefficient construction and display

`QF[float64, 5].init(3.0)` supplies a zero second coefficient. Supply both coefficients for a type with a separate construction API. Zero construction, zero testing, multiplication and inversion have separate requirements. The formatter uses the coefficient's display and retains the existing Modint output. BigInt coefficients support ring arithmetic without assuming general division.
