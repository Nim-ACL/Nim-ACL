import atcoder/extra/debug/dp_trace
var dp = [4, 0]
var calls = 0
var picked = false
proc chmax(a: var int, b: int) =
  inc calls
  picked = b >= a
  if picked: a = b
when defined(naclTraceDP):
  var trace = initDPTrace(3)
traceDPChoice(trace,dp,picked):
  chmax(dp[0], candidateDP(3))
traceDPChoice(trace,dp,picked):
  chmax(dp[0], candidateDP(4))
traceDPChoice(trace,dp,picked):
  chmax(dp[0], candidateDP(8))
traceDPChoice(trace,dp,picked):
  chmax(dp[1], candidateDP(9))
doAssert dp == [8,9] and calls == 4
when defined(naclTraceDP):
  doAssert trace.updates.len == 3 and trace.omitted == 1
  doAssert trace.updates[0].decision == "rejected"
  doAssert trace.updates[1].decision == "accepted"
  doAssert trace.updates[1].before == trace.updates[1].after
  doAssert trace.updates[2].decision == "accepted"
  let exported = trace.exportExecution()
  doAssert exported.events[1].decision == "accepted"
  var filtered = initDPTrace(4,"[1]")
  traceDPChoice(filtered,dp,picked):
    chmax(dp[1], candidateDP(1))
  traceDPChoice(filtered,dp,picked):
    chmax(dp[0], candidateDP(10))
  doAssert filtered.updates.len == 1 and filtered.omitted == 1
  doAssert filtered.updates[0].decision == "rejected"
