import atcoder/extra/debug/dp_trace
import atcoder/modint

type Score = object
  value: int
proc `+=`(x: var Score, y: Score) =
  x.value += y.value * 2

proc genericDP[T](a: T, tracked: static[bool]): array[3,T] =
  result[0] = a
  var dp = result
  when tracked:
    when defined(naclTraceDP):
      var trace = initDPTrace(10)
    traceDP(trace, dp):
      dp[1] = dp[0]
      dp[2] = dp[1]
  else:
    dp[1] = dp[0]
    dp[2] = dp[1]
  result = dp

doAssert genericDP((x: 3, y: 4), true) == genericDP((x: 3, y: 4), false)
doAssert genericDP(Score(value: 7), true) == genericDP(Score(value: 7), false)
type Mint = modint998244353
doAssert genericDP(Mint.init(8), true) == genericDP(Mint.init(8), false)

var a = [Score(value: 1), Score(value: 2)]
var b = [1, 2]
when defined(naclTraceDP):
  var traceA = initDPTrace(10)
  var traceB = initDPTrace(10)
traceDP(traceA, a):
  a[0] += a[1]
traceDP(traceB, b):
  b[0] = a[0].value
  b[1] += b[0]
doAssert a[0].value == 5 and b == [5, 7]
when defined(naclTraceDP):
  doAssert traceA.updates.len == 1 and traceB.updates.len == 2
  doAssert traceB.updates[1].reads[^1].version == 1
