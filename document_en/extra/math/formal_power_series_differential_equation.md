# Differential equations over formal power series

> This example fails its assertion with Nim 1.6.20 and ORC. Use Nim 2.2.

Compute the prefix of a formal solution from its initial value, right-hand side and derivative.

## Minimal example

> **Nim version or configuration restriction** The v0.5.3 check failed with Nim 1.6.20. It ran with Nim 2.2.4, 2.2.10 (C++, ORC, checks enabled).

```nim
import atcoder/modint
import atcoder/extra/math/[formal_power_series, formal_power_series_differential_equation, ntt]

type Mint = modint998244353
type FPS = FormalPowerSeries[Mint]
proc g(f: FPS; n: int): FPS = f.pre(n)
proc derivative(f: FPS; n: int): FPS = initFormalPowerSeries[Mint](@[1])
let f = DifferentialEquation(g, derivative, Mint(1), 4)
doAssert f == @[Mint(1), Mint(1), Mint(1)/Mint(2), Mint(1)/Mint(6)]
```

## Contract and alternatives

`DifferentialEquation(g, gprime, f0, deg)` computes a length-deg formal solution to `f′=g(f)` with `f(0)=f0`. Callbacks take f and a requested length, and evaluate g and its derivative with respect to its argument. The solver doubles precision over O(log deg) stages using integration, exp and inv. The field must allow the required small integer inverses and the selected convolution. For algebraic equations, see [Newton’s method](newton_method.html).
