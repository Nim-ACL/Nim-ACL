# Formal power-series square root

Over an odd-prime coefficient modulus, `sqrt(f,n)` / `f.sqrt(n)` returns an `Option[FormalPowerSeries[T]]` whose square equals f modulo x^n. Missing roots return none. Do not depend on which sign is selected.

## Minimal example

```nim
import std/options
import atcoder/extra/math/fps
type Mint = modint998244353
var f = initFormalPowerSeries[Mint](@[1, 2, 1])
f.resize(4)
let root = f.sqrt(4)
doAssert root.isSome
doAssert (root.get * root.get).pre(4) == f

```

Supply nonempty input and positive coefficient count n. The first nonzero degree must be even, and its coefficient must have a modular square root. The nonzero-constant branch inverts two, excluding characteristic two. This is not a composite-modulus or arbitrary-FieldElem square-root algorithm. Represent zero using a positive-length zero sequence; handle precision zero and empty input in the caller.

The routine combines modSqrt with Newton doubling using FPS inverses. With convolution cost M(n), the typical cost is O(M(n)), with O(M(n) log n) a conservative general bound, plus the constant coefficient's modular-square-root cost. Backend and NTT length restrictions apply. Import the fps facade or explicitly import Modint, ntt and formal_power_series_sqrt. For integer roots use [sqrt_int](sqrt_int.html).

The first nonzero coefficient is searched in the stored input, so coefficients above the requested precision can affect the existence decision. This need not equal taking pre(n) before checking for a root.
