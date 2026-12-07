# Power series composition (Kinoshita–Li)

`composition(outer, inner, d)` returns the coefficients of `outer(inner(x))` below degree d.

## Minimal example

```nim
import atcoder/modint
import atcoder/extra/math/[formal_power_series, composition_kinoshita_li, ntt]

type Mint = modint998244353
let inner = initFormalPowerSeries[Mint](@[0, 1, 1, 0])
let outer = initFormalPowerSeries[Mint](@[1, 2, 3, 0])
let f = composition(outer, inner, 4)
doAssert f == initFormalPowerSeries[Mint](@[1, 2, 5, 6])
```

## Contract and alternatives

Use an inner series with zero constant term and an outer polynomial that fits within the requested length. The example uses modulus 998244353 and imports the NTT explicitly. The modulus limits the supported transform length. With length-d multiplication costing M(d), the halving recursion costs O(M(d) log d). [The other composition routine](composition.html) takes the arguments in the opposite order.
