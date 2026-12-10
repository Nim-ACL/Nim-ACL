import atcoder/modint
import atcoder/extra/math/formal_power_series

type Mint = modint998244353
for input in [newSeq[int](), @[7], @[-2, 0, 5, -1]]:
  let polynomial = initFormalPowerSeries[Mint](input)
  for n in 0 .. input.len + 1:
    let clipped = polynomial.pre(n)
    doAssert clipped.len == min(n, input.len)
    var resized = clipped
    resized.resize(input.len + 2, Mint.init(9))
    for i in 0 ..< resized.len:
      doAssert resized[i] == Mint.init(if i < clipped.len: input[i] else: 9)
    doAssert polynomial == initFormalPowerSeries[Mint](input)
    for x in [-3, 0, 1, 5]:
      var expected = Mint.init(0)
      for i in countdown(clipped.len - 1, 0):
        expected = expected * Mint.init(x) + Mint.init(input[i])
      doAssert clipped.eval(Mint.init(x)) == expected

var defaultFill = initFormalPowerSeries[Mint](@[3])
defaultFill.resize(3)
doAssert defaultFill == initFormalPowerSeries[Mint](@[3, 0, 0])
defaultFill.resize(0)
doAssert defaultFill.len == 0
