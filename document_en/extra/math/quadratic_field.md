# Quadratic extension elements (Quadratic Field)

> The example fails to resolve a type name on Nim 1.6.20. Use Nim 2.2.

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
```

## Usage and requirements

In `QF[T,d]`, T is the coefficient type and d is a compile-time integer. Construct a value with `E.init(a,b)` and read its coefficients through the public fields `a` and `b`. Addition, subtraction, and multiplication use operations on the coefficient type. Inversion and division require the norm a²−db² to be invertible.

For a modular field, a nonsquare d gives a quadratic extension field. The module does not check this property. If d is a square, a nonzero element can have no inverse. Use a nonnegative exponent with `pow`. Addition, subtraction, and multiplication use a constant number of coefficient operations. Inversion requires a coefficient inverse, and powering uses logarithmically many multiplications in the exponent.

See [FFT](fft.html) for approximate real convolution and [NTT](ntt.html) for ordinary modular coefficient sequences.

The example was checked with Nim 2.2.4 and 2.2.10 under refc and ORC. Nim 1.6.20 fails to resolve the typed `init` declaration.
