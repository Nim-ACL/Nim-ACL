import atcoder/extra/math/simplex
proc getEps(T: typedesc[float64]): float64 = 1e-9
proc clone(x: float64): float64 = x
let feasible = twoStageSimplex(@[@[0.0,1.0]], @[2.0], @[1.0,1.0])
doAssert feasible.status == OPTIMAL
doAssert feasible.v == 2.0 and feasible.x == @[0.0,2.0]
doAssert twoStageSimplex(@[@[0.0,1.0]], @[-2.0], @[1.0,1.0]).status == NOSOLUTION
