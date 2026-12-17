# Lightweight naive polynomials

`poly[T] = seq[T]` adds arithmetic, quadratic multiplication, scalar multiplication, Horner evaluation and integration without importing NTT or advanced FPS routines.

## Minimal example

```nim
import atcoder/modint
import atcoder/extra/math/polynomial
let a: poly[int] = @[1, 2]
let b: poly[int] = @[3, 4]
doAssert a * b == @[3, 10, 8]
doAssert a.eval(3) == 7
type Mint = modint998244353
let f: poly[Mint] = @[Mint(2), Mint(6)]
doAssert f.integral() == @[Mint(0), Mint(2), Mint(3)]

```

Coefficients are in increasing degree order. Addition/subtraction zero-extend and do not remove trailing zeros. For two nonempty inputs multiplication returns n+m-1 coefficients. **Empty-input multiplication is not normalized: guard zero polynomials in the caller.** Two empty inputs can request a negative allocation length.

Basic arithmetic needs T(0) and the corresponding coefficient operations. Integration needs `T / int` returning T; it does not silently adapt ordinary integer polynomials to floating division. Standard float alone also lacks this float/int operation; the integration example uses Modint, which supplies a compatible operation. With Modint all required denominators must be units. The integration constant is zero.

Addition/subtraction cost O(max(n,m)), multiplication O(nm), scalar multiplication/evaluation/integration O(n), with result-sized storage. For large degrees or inv/log/exp use [formal_power_series](formal_power_series.html). Both use seq representations, so pay attention to operator overloads if importing them together. Their different purposes and coefficient contracts are preserved.

## Coefficients for Horner evaluation

`polynomial.eval(p, x)` visits coefficients from highest to lowest degree. Types supporting the original constructor and compound assignments retain the original evaluation order, including floating-point results involving NaN, infinity and signed zero. Otherwise, a nonempty polynomial can start at its highest coefficient, with no zero construction required.

For an empty series in the original branch, the result is still `T(0)`. For other types, a visible type-specific `zero(T)` takes precedence, followed by `T(0)` when available. If neither expression is available, evaluation of an empty series raises `ValueError`. Evaluation over a composite modulus needs addition and multiplication, so division and inversion can be absent.

The leading coefficient can share storage with the input for reference-backed types. The new branch prefers non-mutating binary operators when available. Types providing only compound assignment need value semantics or non-aliasing updates.

~~~nim
import atcoder/modint
import atcoder/extra/math/polynomial
import atcoder/extra/numeric/modint_identities

type Mint = StaticModInt[15]
let f = @[Mint.init(2), Mint.init(3), Mint.init(4)]
doAssert polynomial.eval(f, Mint.init(2)) == Mint.init(9)
doAssert polynomial.eval(newSeq[Mint](), Mint.init(2)) == Mint.init(0)
~~~
