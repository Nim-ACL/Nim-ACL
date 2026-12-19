import atcoder/modint
import atcoder/extra/math/quadratic_field
import atcoder/extra/math/batch_inverse

type
  Mint = modint998244353
  Extension = QF[Mint, 5]
  Mod15 = StaticModInt[15]

var values = @[Mint.init(2), Mint.init(3), Mint.init(2)]
var inverses = values.batchInv()
for i, value in values:
  doAssert value * inverses[i] == Mint.init(1)
inverses[0] = Mint.init(0)
doAssert values[0] == Mint.init(2)

let z = Extension.init(2, 1)
let unit = batchInv([z])[0] * z
doAssert unit.a == Mint.init(1) and unit.b == Mint.init(0)

doAssert batchInv(newSeq[Mint]()).len == 0
var rejected = false
try:
  discard batchInv([Mod15.init(2), Mod15.init(6)])
except ValueError:
  rejected = true
doAssert rejected
echo "batch example PASS"
