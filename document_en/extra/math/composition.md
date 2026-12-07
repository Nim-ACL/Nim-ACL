# Power series composition (square-root blocking)

`composition(inner, outer, d)` returns the coefficients of `outer(inner(x))` below degree d.

## Minimal example

```nim
import atcoder/modint
import atcoder/extra/math/[formal_power_series, composition]

type Mint = modint998244353
let inner = initFormalPowerSeries[Mint](@[0, 1, 1, 0])
let outer = initFormalPowerSeries[Mint](@[1, 2, 3, 0])
let f = composition(inner, outer, 4)
doAssert f == initFormalPowerSeries[Mint](@[1, 2, 5, 6])
```

## Contract and alternatives

This is an experimental implementation. Keep both inputs within the requested length. The example uses a zero constant term for the inner series. For length d, the implementation builds O(√d) powers. The coefficient matrix product uses O(d²) coefficient operations, in addition to the transforms and convolutions. [The other composition routine](composition_kinoshita_li.html) takes the arguments in the opposite order.
