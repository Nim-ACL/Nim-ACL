import atcoder/extra/math/[fps, chirp_z]

type Mint = modint998244353
let f = initFormalPowerSeries[Mint](@[1, 1, 1])
# f(2), f(6), f(18)
doAssert ChirpZ(f, Mint(3), 3, Mint(2)) ==
  initFormalPowerSeries[Mint](@[7, 43, 343])
doAssert ChirpZ(f, Mint(0), 3, Mint(2)) ==
  initFormalPowerSeries[Mint](@[7, 1, 1])
doAssert f == initFormalPowerSeries[Mint](@[1, 1, 1])
