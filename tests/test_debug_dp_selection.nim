import atcoder/extra/debug/dp_trace
var dp = [4, 2, 0]
var picked = false
proc chmax(a: var int, b: int) =
  picked = b >= a
  if picked: a = b
when defined(naclTraceDP):
  var trace = initDPTrace(10)
traceDPSelect(trace,dp,picked):
  chmax(dp[2],candidateDP(dp[0]+3))
traceDPSelect(trace,dp,picked):
  chmax(dp[2],candidateDP(dp[1]))
traceDPSelect(trace,dp,picked):
  chmax(dp[1],candidateDP(dp[2]+1))
doAssert dp == [4,8,7]
when defined(naclTraceDP):
  doAssert trace.updates[0].selectionKnown
  doAssert trace.updates[0].selectedDependencies == @[0]
  doAssert trace.updates[1].reads[^1].key == "[1]"
  doAssert trace.updates[1].selectionKnown
  doAssert trace.updates[1].selectedDependencies == @[1]
  doAssert trace.updates[2].selectedDependencies == @[2]
  let exported = trace.exportExecution()
  doAssert exported.events[1].selectedDependencies == @[1]
  trace.invalidateDP()
  traceDPSelect(trace,dp,picked):
    chmax(dp[0],candidateDP(dp[1]))
  doAssert trace.updates[3].selectedDependencies == @[-1]
  traceDPChoice(trace,dp,picked):
    chmax(dp[0],candidateDP(9))
  doAssert not trace.updates[4].selectionKnown
  proc chmin(a:var int,b:int) =
    picked = true
    a = b+1
  traceDPSelect(trace,dp,picked):
    chmin(dp[0],candidateDP(9))
  doAssert not trace.updates[5].selectionKnown
