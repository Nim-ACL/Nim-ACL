import atcoder/extra/math/simplex
proc getEps(T: typedesc[float64]): float64 = 1e-9
proc clone(x: float64): float64 = x

for rhs in [1.0 / 35184372088832.0, -1.0 / 35184372088832.0]:
  let impossible = twoStageSimplex(@[@[0.0], @[1.0]], @[rhs, 2.0], @[3.0])
  doAssert impossible.status == NOSOLUTION
