import atcoder/extra/math/simplex
proc getEps(_: typedesc[float64]): float64 = 1e-10
proc clone(x: float64): float64 = x
let d = 1.0 / 3.0
let answer = twoStageSimplex(@[@[3.0,1.0],@[1.0,d]], @[3.0,1.0], @[0.0,-1.0])
doAssert answer.status == UNKNOWN
echo answer.status, " ", answer.v, " ", answer.x
