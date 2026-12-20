# Formal power-series core

> The older `pow` has precision-boundary limitations for series with leading zeros. Handle a shift completely outside the requested precision at the call site.

Represent coefficients in increasing degree order using sequences. For common Modint use, the [fps facade](fps.html) combines the backend imports. The existing [background explanation](https://trap.jp/post/1657/) is retained.

## Minimal example

```nim
import atcoder/modint
import atcoder/extra/math/[ntt, formal_power_series]
type Mint = modint998244353
let f = initFormalPowerSeries[Mint](@[1, -1])
let inverse = f.inv(5)
doAssert inverse == initFormalPowerSeries[Mint](@[1, 1, 1, 1, 1])
doAssert (f * inverse).pre(5) == initFormalPowerSeries[Mint](@[1, 0, 0, 0, 0])

```

## Construction and representation

`FormalPowerSeries[T]`, `Poly[T]`, and `FPS[T]` share a sequence representation. `initFormalPowerSeries[T](n)` creates n zeros; the sequence overload or `FormalPowerSeries[T].init(@[...])` constructs coefficients. The core numeric-array overload has a known length-inference limitation; convert with `@array`. The facade's F constructor also supports arrays.

Indices are degrees. Length counts stored coefficients, including trailing zeros. `pre(n)` only truncates; `resize(n)` also zero-pads; `shrink()` removes trailing zeros. Nonnegative `shl` / `shr` shift degrees, and `rev(n)` adjusts stored length before reversal.

## Operations and contracts

Addition/subtraction, multiplication, scalar division, differentiation, integration and evaluation are provided. `/` is FPS division, whereas `div` / `mod` are polynomial quotient/remainder. FPS division may grow to the intermediate product length instead of automatically truncating to the requested working precision. For an inverse alone, `f.inv(n)` is simpler.

`inv(n)` needs a nonempty input with invertible constant term; log needs constant one, exp constant zero. `pow(k,n)` accounts for leading zeros and required precision. Nonnegative exponents are the ordinary case; legacy negative-exponent handling requires an invertible constant term. For positive precision exponent zero returns the unit series. Existing `powMod`, `gcd`, sparse-series and expression-construction APIs remain available.

Even with a prime modulus, integration/log/exp/pow require invertible denominators, normally with requested precision below the modulus. Structural FieldElem checking proves neither field axioms nor primality. A polynomial divisor must be nonempty with an invertible leading coefficient and normalized trailing zeros.

**Empty input and precision zero have operation-specific known limitations.** Handle zero precision by returning an empty sequence; represent zero for exp/sqrt using a positive-length zero sequence. Constant log can return fewer zero coefficients than requested. Existing constant-divisor/empty-remainder defects are not claimed fixed. See [coefficient and precision contracts](fps.html#basic-usage).

## Backends and cost

Use ntt with Modint, or explicitly import fft with this core for floating coefficients. Advanced operations need compatible fft/ifft/dot; multiplication can fall back to a quadratic routine. Check the backend's moduli, transform lengths and CRT bounds.

Stored-length-n addition, differentiation, integration and evaluation take O(n). With convolution cost M(n), inverse/log/exp use doubling, typically O(M(n)); O(M(n) log n) is a conservative general upper bound. Naive multiplication is O(nm). Include coefficient-operation costs for large types. Square roots are a [separate module](formal_power_series_sqrt.html); [polynomial](polynomial.html) is a lightweight small-degree alternative.

For static Modint 998244353, `inv(n)` completes the last one to eight coefficients directly when at least 256 coefficients are already available. It reuses the inverse's constant coefficient and avoids the final doubled transform, including on the scalar backend.

## Formatting coefficients

`toStr` prints all stored coefficients in degree order, including stored zeros, as `coefficient x^degree` joined with `+`. An empty sequence produces the empty string. Coefficients use their own `$` representation.

```nim
import atcoder/modint
import atcoder/extra/math/formal_power_series
type Mint = modint998244353
let coefficients = initFormalPowerSeries[Mint](@[2, 0, 5])
doAssert coefficients.toStr == "2 x^0+0 x^1+5 x^2"
doAssert initFormalPowerSeries[Mint](0).toStr == ""
```

Fixed-array initialization evaluates the input once and copies the coefficients directly into the FPS. Nim 2.2.4 and 2.2.10 were checked with empty arrays, single coefficients, nonzero lower bounds, and normal seq inputs. The pre-existing Nim 1.6.20 static-length instantiation limitation remains.

Multiplication assignment `f *= g` replaces `f` after the existing convolution provider finishes reading both operands. You can pass the same series twice to square it. A product with an empty operand is empty. With refc, explicitly sharing a sequence buffer via `system.shallow` can let the existing fast convolution change input coefficients or lengths. Avoid that flag for inputs that must behave as independent values.

## Exponential coefficient ownership

For a nonempty series with constant coefficient zero, exp computes the requested positive number of coefficients. The fast doubling path computes the integral's zero prepend and the derivative's slice before replacing their work buffers. This preserves the coefficients on affected Nim 1.6.20 ARC/ORC builds and leaves the caller's series and asymptotic cost unchanged.

The public diff and integral routines return separate series. For empty input, diff returns an empty series and integral returns a single zero coefficient. Integration requires the coefficient type to support division by the relevant positive indices. The independent coefficient recurrence and input snapshots cover both sides of the doubling boundaries. Formal performance and online judge behavior are unverified.

## Division assignment ownership

For a nonempty divisor with invertible constant coefficient, `f /= g` applies the division policy of the imported FPS backend and replaces `f` with the result. The direct fallback keeps the input coefficient count; use `divNaive(f, g, n)` for an explicit supported truncation length. Polynomial quotient `div` is a separate operation. The fallback finishes reading the dividend before moving the result into it, including when both operands designate the same sequence. The arithmetic cost and precision rules of the backend are preserved.

```nim
var f = @[Mint.init(2), Mint.init(1)]
let g = @[Mint.init(1), Mint.init(1)]
f /= g
doAssert f == @[Mint.init(2), Mint.init(-1)]
```

The example assumes `type Mint = modint998244353` and imports `atcoder/modint` and `atcoder/extra/math/formal_power_series`. Formal timing and online judge behavior remain unmeasured.

Dense addition and subtraction use a contiguous coefficient loop for the standard static ModInt modulo 998244353. The result preserves the longer input length. The usual operators continue to support empty inputs, self-assignment, and self-addition or subtraction.
