import atcoder/extra/math/simplex

proc getEps(T: typedesc[float64]): float64 = 1e-9
proc clone(x: float64): float64 = x

type Result = tuple[status: TwoStageSimplexResult, v: float64, x: seq[float64]]
type Solve = proc(A: seq[seq[float64]], b, c: seq[float64]): Result {.nimcall.}
let solve: Solve = twoStageSimplex[float64]
for x in 0..5:
  for y in 0..5:
    let answer = solve(@[@[1.0, 0.0], @[0.0, 2.0]],
                       @[float64(x), 2.0 * float64(y)], @[3.0, -1.0])
    doAssert answer.status == OPTIMAL
    doAssert answer.x == @[float64(x), float64(y)]
    doAssert answer.v == float64(3*x - y)
