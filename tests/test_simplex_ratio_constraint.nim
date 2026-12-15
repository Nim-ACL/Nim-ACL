import atcoder/extra/math/simplex

proc getEps(_: typedesc[float]): float = 1e-10
proc clone(value: float): float = value

# Minimize -x+y for 0<=x<=1, 0<=y<=5 and -4*y<=3.
let a = @[@[1.0,0.0,1.0,0.0,0.0], @[0.0,-4.0,0.0,1.0,0.0],
          @[0.0,1.0,0.0,0.0,1.0]]
let answer = twoStageSimplex(a, @[1.0,3.0,5.0], @[-1.0,1.0,0.0,0.0,0.0])
doAssert answer.status == OPTIMAL
doAssert answer.x == @[1.0, 0.0, 0.0, 3.0, 5.0]
doAssert answer.v == -1.0
