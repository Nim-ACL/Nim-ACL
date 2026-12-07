# Newton iteration for power-series equations

> This example fails at runtime on Nim 1.6.20 with ORC. Use Nim 2.2.

Extend a known constant term of F to approximate a formal power-series solution to G(F)=0. The example solves F²=1+x starting from constant term 1. It was checked on Nim 2.2.4 and 2.2.10 with refc/ORC and on Nim 1.6.20 with refc. On Nim 1.6.20 ORC the current implementation fails the constant-term check during inversion.

## Minimal example

> **Nim version or configuration restriction** The v0.5.3 check failed with Nim 1.6.20. It ran with Nim 2.2.4, 2.2.10 (C++, ORC, checks enabled).

```nim
import atcoder/extra/math/[fps, newton_method]

type Mint = modint998244353
type Series = FormalPowerSeries[Mint]

let a = initFormalPowerSeries[Mint](@[1, 1])
proc equation(f: Series, d: int): tuple[g, dgdf: Series] =
  ((f * f - a).pre(d), f * Mint(2))

let f = newtonMethod(equation, Mint(1), 6)
doAssert f.len == 6
doAssert (f * f).pre(6) == initFormalPowerSeries[Mint](@[1, 1, 0, 0, 0, 0])
```

## API and requirements

`newtonMethod(calc_g, f0, deg)` requests deg coefficients. The callback receives the current F and a requested length d and returns G(F) and its partial derivative with respect to F. For a simple root, supply a constant term that solves the constant equation and an invertible constant derivative. The [formal power series](formal_power_series.html) coefficient requirements apply.

There are O(log deg) lifting stages, each using the callback, series inversion, and multiplication. The method does not test for convergence at arbitrary multiple roots. For the special case of a square root, also consider [the dedicated operation](formal_power_series_sqrt.html).
