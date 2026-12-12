discard """
  cmd: "nim cpp -r $file"
"""
import atcoder/modint
import atcoder/extra/math/formal_power_series

type Mint = modint998244353
let p = initFormalPowerSeries[Mint](@[2, 0, 5])
doAssert p.toStr == "2 x^0+0 x^1+5 x^2"
doAssert initFormalPowerSeries[Mint](0).toStr == ""
doAssert initFormalPowerSeries[Mint](@[0]).toStr == "0 x^0"
