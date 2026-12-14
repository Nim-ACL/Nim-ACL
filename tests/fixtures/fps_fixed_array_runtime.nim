import atcoder/modint
import atcoder/extra/math/formal_power_series

type Mint = modint998244353
let emptyInput: array[0, int] = []
let singleton: array[1, float] = [2.75]
let ordinary: array[3, int] = [2, 0, 5]
let shifted: array[4 .. 6, int] = [9, 5, -2]
doAssert initFormalPowerSeries[Mint, 0](emptyInput).len == 0
doAssert initFormalPowerSeries[float, 1](singleton) == @[2.75]
doAssert initFormalPowerSeries[Mint, 3](ordinary) == @[Mint.init(2), Mint.init(0), Mint.init(5)]
when compiles(initFormalPowerSeries[float, 3](shifted)):
  doAssert initFormalPowerSeries[float, 3](shifted) == @[9.0, 5.0, -2.0]
  echo "shifted accepted"
else:
  echo "shifted rejected by zero-based index type"
var calls = 0
proc coeff(): array[2, float] =
  inc calls
  [1.25, -0.5]
doAssert initFormalPowerSeries[float64, 2](coeff()) == @[1.25, -0.5]
doAssert calls == 1
doAssert initFormalPowerSeries[Mint](@[2, 0, 5]).eval(Mint.init(2)).val == 22
let values = @[Mint.init(1), Mint.init(3)]
doAssert initFormalPowerSeries[Mint](values) == values
