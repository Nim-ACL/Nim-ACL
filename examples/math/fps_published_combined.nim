import atcoder/modint
import atcoder/extra/math/[formal_power_series, ntt, quadratic_field]
import atcoder/extra/math/[fps_literal, fps_backend_998244353, fps_backend_qf]

type
  Mint = modint998244353
  F = FormalPowerSeries[Mint]
  Q = Mint{5}
  Other = modint1000000007

enableFpsLiterals(F, Mint)
let t = polynomialX(Mint)
let f = F{1, 2, 3}
let g = F{@[1, 2, 3]}
let h = F{t^2 + 3*t + 2}
let p = product(Direct998, h, h)
doAssert f == g and f == F.init(@[1, 2, 3])
doAssert h == F{2, 3, 1}
doAssert p == F{4, 12, 13, 6, 1}
doAssert p == h * h and F{}.len == 0 and F{0}.len == 1
let r = Direct998.inverse(h,5)
doAssert product(Direct998,h,r)[0..4] == F{1,0,0,0,0}
let quadratic = @[Q.init(2,1),Q.init(1)]
let square = product(DirectQf,quadratic,quadratic)
doAssert square == @[Q.init(9,4),Q.init(4,2),Q.init(1)]
doAssert product(DirectQf,quadratic,DirectQf.inverse(quadratic,4))[0..3] ==
  @[Q.init(1),Q.init(0),Q.init(0),Q.init(0)]
var other = newSeq[Other](65)
other[0] = Other.init(2)
let otherProduct = ntt.multiply(other,other)
doAssert otherProduct.len == 129 and otherProduct[0] == Other.init(4)
for i in 1..<otherProduct.len: doAssert otherProduct[i] == Other.init(0)
echo "Published scoped FPS and explicit providers passed"
