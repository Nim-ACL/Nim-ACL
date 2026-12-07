# FPS facade

`atcoder/extra/math/fps` is a convenience facade for modint-based formal power series.

The existing `atcoder/extra/math/formal_power_series` module is kept compatible. If you want to explicitly choose a convolution backend or use more generic coefficient types, import `formal_power_series` directly.

## Import

~~~nim
import atcoder/extra/math/fps
~~~

The `fps` module is intended as a short competitive-programming entry point for modint + NTT based formal power series.

## Basic usage

<!-- nim-line-numbers -->
~~~nim
import atcoder/extra/math/fps

type mint = modint998244353

useFPS(mint{x}, F, prec = 100)

let f = F(@[0, 1]) # resized to length 100
let g = f.exp()    # length 100
let h = f.exp(50)  # explicit length 50 overrides the default
~~~

`useFPS(mint{x}, F, prec = 100)` declares the coefficient type `mint`, the variable name `x`, the constructor name `F`, and the default precision `100`.

## Custom variable name

~~~nim
useFPS(mint{y}, G, prec = 50)

let f = G(y)
~~~

Use `mint{y}` to inject `y` as the formal variable.

## Default precision

When the length is omitted, constructors such as `F(@[...])` and `F(x)` resize the series to the default precision.

~~~nim
useFPS(mint{x}, F, prec = 8)

let f = F(@[0, 1])
doAssert f.len == 8
~~~

An explicit length always overrides the default.

~~~nim
let f = F(@[0, 1], 3)
doAssert f.len == 3
~~~

Existing FPS methods such as `f.exp()` usually use the current length of the input series. Therefore, resizing at construction time makes `f.exp()` use the declared default precision.

## Difference from formal_power_series

- `formal_power_series` is the compatibility-oriented low-level module.
- `fps` is a convenience facade for modint + NTT usage.
- The existing behavior of `formal_power_series` is not changed.

## SageMath-like string declaration

`useFPSDecl` provides a SageMath-like string declaration helper.

~~~nim
useFPSDecl(H = mint{z}, prec = 6)

let f = H(z)
let g = f.exp()
~~~

This declares `H` as the constructor name, `mint` as the coefficient type, `z` as the formal variable name, and `6` as the default precision.

The more basic Nim-style syntax is:

~~~nim
useFPS(mint{z}, H, prec = 6)
~~~

`useFPSDecl` is a convenience helper for readability. If you prefer type resolution and editor support, use `useFPS(mint{z}, H, prec = 6)`.

You can also write the declaration as a string.

~~~nim
useFPSDecl("H = mint{z}", prec = 6)
~~~

## Angle-bracket string declaration

In string declarations, both `mint{z}` and `mint<z>` are supported.

~~~nim
useFPSDecl("L = mint<t>", prec = 9)

let f = L(t)
~~~

`mint<t>` is convenience syntax only inside a string declaration. In normal Nim syntax, use `useFPSDecl(L = mint{t}, prec = 9)` or `useFPS(mint{t}, L, prec = 9)`.

## Default precision and existing operations

Constructors provided by the `fps` facade resize the series to `prec` when the length is omitted.

Therefore, existing FPS methods that use the input length naturally follow the default precision chosen at construction time.

~~~nim
useFPS(mint{x}, F, prec = 8)

let f = F(1 + x)   # length 8
let g = f.inv()    # length 8
let h = F(x).exp() # length 8; constant term zero
~~~

An explicit length always overrides the default precision.

~~~nim
let f = F(1 + x, 4)
doAssert f.len == 4
~~~

## Default precision with additional operations

The `fps` facade also imports/exports `formal_power_series_sqrt`, so `sqrt` is available from the same entry point.

~~~nim
import std/options
import atcoder/extra/math/fps

type mint = modint998244353
useFPS(mint{x}, F, prec = 8)

let f = F(1 + 2 * x + x^2)
let g = f.sqrt()

doAssert g.isSome
doAssert g.get.len == 8
~~~

Existing `formal_power_series` operations such as `powMod` and `eval` can also be used as usual.

~~~nim
let base = F(@[0, 1])
let m = F(@[-1, 0, 0, 1], 4) # x^3 - 1
let r = base.powMod(5, m)    # x^5 mod (x^3 - 1) = x^2

doAssert r[2] == mint(1)

let h = F(@[1, 2, 3])
doAssert h.eval(mint(2)) == mint(17)
~~~

## String constructor and log / exp

Constructors from strings such as `F("x")` also follow the default precision.

~~~nim
useFPS(mint{x}, F, prec = 8)

let f = F("x")
doAssert f.len == 8
~~~

`log` and `exp` can be used through the usual input-length behavior.

~~~nim
let f = F(1 + x)
let g = f.log()
let h = g.exp()

doAssert g.len == 8
doAssert h.len == 8
doAssert h[0] == mint(1)
doAssert h[1] == mint(1)
~~~

Explicit lengths still override the default.

~~~nim
let g = f.log(5)
let h = g.exp(5)

doAssert g.len == 5
doAssert h.len == 5
~~~

## Constructor overload examples

The `fps` facade constructors accept arrays, `seq[int]`, `seq[mint]`, existing FPS values, and formal variables.

<!-- nim-line-numbers -->
~~~nim
useFPS(mint{x}, F, prec = 8)

let a = F([1, 2, 3])
let b = F(@[mint(1), mint(2), mint(3)])
let c = F(x, 4)

doAssert a.len == 8
doAssert b.len == 8
doAssert c.len == 4
~~~

You can also pass an existing FPS and only change its length.

<!-- nim-line-numbers -->
~~~nim
let f = F(@[1, 2, 3])
let g = F(f, 5)
let h = F(f, 2)

doAssert g.len == 5
doAssert h.len == 2
~~~

## Arrays, precision, and coefficient requirements

`FormalPowerSeries[T]` is a seq of coefficients in ascending degree order. The core array constructor has a known length-inference limitation. Convert it to a seq with `initFormalPowerSeries[T](@a)` or `FormalPowerSeries[T].init(@a)`. The fps facade constructor with a default precision accepts arrays. Existing seq constructors, `useFPS`, and `useFPSDecl` remain available.

An operation's `deg` is a coefficient count: compute modulo x^deg. Its default is the stored input length. `pre(n)` only truncates; use `resize(n)` for an exact stored length. Trailing zeros remain until `shrink()` is called. In particular, the logarithm of a constant can store fewer zero coefficients than a positive requested precision.

- Precision zero and empty inputs have known boundary defects in some operations. Return an empty seq at the call site when no coefficients are needed. For zero inputs to exp/sqrt, resize a zero series to the positive requested precision first.
- At positive precision, inv needs a nonempty input with a unit constant; log needs a nonempty input with constant one; exp needs a nonempty input with constant zero.
- pow normally takes a nonnegative integer exponent; existing negative powers of unit series remain available. Exponent zero returns the unit series at positive precision. If the valuation v satisfies v*k >= deg, the result is zero. Otherwise log/exp compute only the remaining precision.
- sqrt targets odd prime fields: the first nonzero degree must be even and its coefficient must have a square root. Failure is none. General coefficient rings and characteristic two are not promised.
- Even over a prime modulus, log/exp/integration/pow require invertible integer denominators. Normally keep the coefficient count below the modulus. A composite modulus is not a field.
- Multiplication requires a matching convolution backend, including its transform-length and CRT reconstruction bounds. The existing fps facade remains the modint entry point. Float users keep the explicit fft plus formal_power_series imports.
- `/` is FPS division; `div` and `mod` return polynomial quotient and remainder. A polynomial divisor must be nonempty with a nonzero, invertible leading coefficient. Normalize its trailing zeros first.
- Multipoint evaluation permits repeated points. Interpolation requires equal input lengths, distinct points, and invertible differences. Keep the existing multipoint_evaluation and polynomial_interpolation imports.

<!-- nim-line-numbers -->
```nim
import std/options
import atcoder/extra/math/fps

type mint = modint998244353
type P = FormalPowerSeries[mint]
let a = P.init(@[1, 2, 3])
doAssert a == initFormalPowerSeries[mint](@[1, 2, 3])

doAssert P.init(@[0,0,0]).exp(3) == P.init(@[1, 0, 0])
doAssert P.init(@[0,0,0]).sqrt(3).get == P.init(@[0, 0, 0])

useFPS(mint{x}, F, prec = 9)
let dice = F(x + x^3 + x^4 + x^6)
doAssert dice.pow(2)[7] == 4
doAssert dice.pow(9) == F(0)
let e = F(x).exp()
doAssert e.log() == F(x)

doAssert P.init(@[1, 1]).pow(-1, 4) == P.init(@[1, -1, 1, -1])
```

## Constructor length versus operation precision

`useFPS(..., prec=n)` sets the default constructor length. It does not automatically truncate every operation to n coefficients. Series division may return a longer product; apply `.pre(n)` when needed. When only an inverse is required, the existing `f.inv(n)` is shorter and avoids unnecessary coefficients.
