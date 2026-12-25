import atcoder/extra/debug/dp_trace

var dp = [0, 0, 0]
when defined(naclTraceDP):
  import std/[os, strutils]
  var trace = initDPTrace()
# The writes between the traced operations are opaque to the trace.
dp[0] = 4
invalidateDP(trace)
traceDP(trace, dp):
  dp[1] = dp[0]
dp[0] = 9
invalidateDP(trace)
traceDP(trace, dp):
  dp[2] = dp[0]
doAssert dp == [9, 4, 9]
when defined(naclTraceDP):
  doAssert trace.updates.len == 2
  doAssert trace.updates[0].reads[0].version == -1
  doAssert trace.updates[1].reads[0].version == -1
  let path = getCurrentDir() / "unknown_history.dot"
  trace.saveDOT(path)
  let dot = readFile(path)
  doAssert "omitted [0] = 4" in dot
  doAssert "omitted [0] = 9" in dot
  doAssert "i1 -> u1" in dot
  doAssert "i2 -> u2" in dot
