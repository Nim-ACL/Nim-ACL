import atcoder/modint
import atcoder/extra/math/[formal_power_series, fps_quadratic, quadratic_field, ntt]

useStaticModInt(M17, 17)
useStaticModInt(M15, 15)
type Q = QF[M17,3]
type C = QF[M15,0]

proc reference(a,b: seq[Q]): seq[Q] =
  result = newSeq[Q](a.len+b.len-1)
  for i,x in a:
    for j,y in b: result[i+j] = result[i+j]+x*y

var f: seq[Q]
var b: seq[Q]
for i in 0..<65:
  f.add(Q.init(i mod 7-3, i mod 5-2))
  b.add(Q.init(i mod 4-1, i mod 3-1))
f[0]=Q.init(1,1)
for n in [1, 8, 17, 64, 65, 129]:
  let inverse = f.inv(n)
  let product = reference(f,inverse)
  doAssert inverse.len == n and product[0] == Q.init(1)
  for i in 1..<n: doAssert product[i] == Q.init(0)
doAssert multiplyQuadraticSplit(f,b)==reference(f,b)

let nonunit = @[C.init(3,1)]
try:
  discard nonunit.inv(1)
  doAssert false
except ValueError: discard
let unit = @[C.init(2,1)]
doAssert unit.inv(1)[0]*unit[0]==C.init(1)

type Fast = modint998244353
type FastQ = QF[Fast,5]
try:
  discard @[FastQ.init(1)].inv((1 shl 23)+1)
  doAssert false
except ValueError: discard

let ordinary = initFormalPowerSeries[Fast](@[Fast.init(1),Fast.init(1)])
doAssert ordinary.inv(3)== @[Fast.init(1),Fast.init(-1),Fast.init(1)]
echo "capacity oracle passed"
