# Coefficients across powers of a series

Extract one fixed-degree coefficient from each product f(x)ⁱg(x).

## Minimal example

```nim
import atcoder/modint
import atcoder/extra/math/[formal_power_series, power_projection, ntt]

type Mint = modint998244353
let f = initFormalPowerSeries[Mint](@[0, 1, 1])
let g = initFormalPowerSeries[Mint](@[1, 1, 0])
doAssert power_projection(f, g) == initFormalPowerSeries[Mint](@[0, 2, 1])
```

## Contract and alternatives

Pass nonempty f and g of equal length n+1, with zero constant term in f. Result i is `[x^n] f(x)^i g(x)`. The algorithm halves one degree dimension at a time, taking O(log n) stages of two-dimensional convolution. Import the NTT as shown and choose a supported modulus. For a coefficient of a single rational series, see [Coefficient of a generating function](coef_of_generating_function.html).
