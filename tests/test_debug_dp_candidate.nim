import atcoder/extra/debug/dp_trace
var calls = 0
proc next(value: int): int =
  inc calls
  value
proc chmax(a: var int, b: int) =
  if a < b: a = b
var dp = [4, 0]
when defined(naclTraceDP):
  var trace = initDPTrace(8)
traceDP(trace, dp):
  chmax(dp[0], candidateDP(next(3)))
  chmax(dp[0], candidateDP(next(8)))
  dp[1] = candidateDP(dp[0] + next(2))
  dp[0] += 0
doAssert dp == [8, 10] and calls == 3
when defined(naclTraceDP):
  doAssert trace.updates.len == 4
  doAssert trace.updates[0].hasCandidate
  doAssert trace.updates[0].candidate == "3"
  doAssert trace.updates[0].before == "4" and trace.updates[0].after == "4"
  doAssert trace.updates[1].candidate == "8" and trace.updates[1].after == "8"
  doAssert trace.updates[2].candidate == "10"
  doAssert trace.updates[2].reads[0].version == 2
  doAssert not trace.updates[3].hasCandidate
  let exported = trace.exportExecution()
  doAssert exported.events[0].candidate == "3"
  doAssert exported.events[0].statement.len > 0

block:
  proc candidateDP(x: int): int = x + 100
  when defined(naclTraceDP):
    var shadowTrace = initDPTrace(2)
  traceDP(shadowTrace,dp):
    dp[0] = candidateDP(1)
  doAssert dp[0] == 101
  when defined(naclTraceDP):
    doAssert not shadowTrace.updates[0].hasCandidate
