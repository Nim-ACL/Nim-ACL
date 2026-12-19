import atcoder/extra/math/simplex
proc getEps(_: typedesc[float64]): float64 = 1e-10
proc clone(x: float64): float64 = x

let d = 1.0 / 3.0
for reversed in [false, true]:
  let answer = if reversed:
    twoStageSimplex(@[@[6.0,2.0*d],@[3.0,d]], @[6.0,3.0], @[-1.0,0.0])
  else:
    twoStageSimplex(@[@[3.0,d],@[6.0,2.0*d]], @[3.0,6.0], @[-1.0,0.0])
  doAssert answer.status == OPTIMAL and answer.v == -1.0 and answer.x == @[1.0,0.0]
