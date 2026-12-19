import atcoder/extra/math/simplex
proc getEps(_: typedesc[float32]): float32 = 1e-5'f32
proc clone(x: float32): float32 = x

let bounded = twoStageSimplex(@[@[-1'f32,0],@[1'f32,1]], @[0'f32,1], @[-1'f32,0])
doAssert bounded.status == OPTIMAL and bounded.x == @[0'f32,1] and bounded.v == 0
let infeasible = twoStageSimplex(@[@[1'f32],@[1'f32]], @[1'f32,2], @[1'f32])
doAssert infeasible.status == NOSOLUTION
let unbounded = twoStageSimplex(@[@[1'f32,-1],@[2'f32,-2]], @[0'f32,0], @[-1'f32,0])
doAssert unbounded.status == UNBOUNDED
echo "float32 feasible, infeasible and unbounded statuses"
