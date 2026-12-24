import atcoder/extra/debug/dp_trace

var dp = [1, 5]
var calls = 0
proc chmax(x: var int, y: int) =
  inc calls
  if y mod 2 == 0 and x < y: x = y
proc chmin(x: var int, y: int) =
  inc calls
  if y mod 2 == 0 and x > y: x = y
when defined(naclTraceDP):
  var log = initDPTrace(8)
traceDP(log, dp):
  chmax(dp[0], dp[1])
  chmax(dp[0], dp[1] + 1)
  chmin(dp[0], dp[1])
doAssert calls == 3, "update operation was bypassed"
doAssert dp == [6, 5]
when defined(naclTraceDP):
  doAssert log.updates.len == 3
  doAssert log.updates[0].before == "1" and log.updates[0].after == "1"
  doAssert log.updates[1].after == "6"
  doAssert log.updates[2].after == "6"
when defined(naclTraceDP):
  var limited = initDPTrace(0)
  traceDP(limited, dp):
    chmax(dp[0], dp[1] + 3)
  doAssert calls == 4 and dp[0] == 8
  doAssert limited.updates.len == 0 and limited.omitted == 1
