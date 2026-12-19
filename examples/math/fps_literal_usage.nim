import atcoder/modint
import atcoder/extra/math/[formal_power_series, fps_literal, ntt]

type Mint = modint998244353
type F = FormalPowerSeries[Mint]
type Legacy = Mint{7}
doAssert Legacy.init(@[1,2]) == @[Mint.init(1),Mint.init(2)]

block:
  enableFpsLiterals(F,Mint)
  let t = polynomialX(Mint)
  let x = "caller name is independent"
  let a = 3
  let b = Mint.init(4)
  let c = 5
  doAssert F{}.len == 0 and F{0}.len == 1
  doAssert F{1,2,3} == F{@[1,2,3]}
  doAssert F{t} == F{0,1} and F{t^0} == F{1}
  doAssert F{t^2+3*t+2} == F{2,3,1}
  doAssert F{(t+1)*(t-1)} == F{-1,0,1}
  doAssert F{t^2-t^2+1} == F{1,0,0}
  doAssert F{-t+1} == F{1,-1}
  doAssert F{a*t^2+b*t+c} == F{5,4,3}
  doAssert x.len > 0 and F.init(@[1,2]) == F{1,2}
  var order: seq[int]
  proc once(i:int): int =
    order.add i
    i
  doAssert F{once(1),once(2)} == F{1,2}
  doAssert F{once(3)*t+once(4)} == F{4,3}
  doAssert order == @[1,2,3,4]
  var owned = @[Mint.init(7)]
  var copy = F{owned}
  copy[0] = Mint.init(8)
  doAssert owned[0] == Mint.init(7)
  proc generic[C](a:C): F =
    let u = polynomialX(Mint)
    F{a*u+2}
  doAssert generic(Mint.init(6)) == F{2,6}
  when defined(negativeExponent): discard F{t^(-1)}
  when defined(unsupportedDivision): discard F{t/2}
  when defined(mixedModuli): discard F{modint1000000007.init(3)*t}
  try:
    discard F{(t^32)^32}
    doAssert false
  except ValueError: discard

block:
  type Z = seq[int]
  enableFpsLiterals(Z,int)
  let u = polynomialX(int)
  doAssert Z{u^2+3*u-2} == @[-2,3,1]
  doAssert Z{0}.len==1 and Z{}.len==0
  doAssert Z{@[4,5]} == @[4,5]
echo "FPS literal ownership, coefficient types, and expression checks passed"
