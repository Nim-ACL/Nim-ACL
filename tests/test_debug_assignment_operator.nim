import atcoder/extra/debug/dp_trace
import atcoder/extra/other/assignment_operator
var dp = [1,4]
var calls = 0
proc idx(i:int):int =
  inc calls
  i
when defined(naclTraceDP):
  var log = initDPTrace()
traceDP(log,dp):
  dp[idx(0)].max= dp[idx(1)] + 1
  dp[idx(1)].min= dp[idx(0)] - 2
doAssert dp == [5,3] and calls == 4
when defined(naclTraceDP):
  doAssert log.updates.len == 2
  doAssert log.updates[0].operation == "max=" and log.updates[0].after == "5"
  doAssert log.updates[1].operation == "min=" and log.updates[1].after == "3"
  doAssert log.updates[1].reads[^1].version == 1
