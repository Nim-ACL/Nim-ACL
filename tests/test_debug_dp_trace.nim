import atcoder/extra/debug/dp_trace

var dp = [1, 2, 0]
var calls = 0
proc index(i: int): int =
  inc calls
  i
proc amount(): int =
  inc calls
  3
proc chmax(x: var int, y: int) =
  if x < y: x = y
proc chmin(x: var int, y: int) =
  if x > y: x = y

when defined(naclTraceDP):
  var log = initDPTrace(3)
traceDP(log,dp):
  dp[index(1)] += dp[index(0)] + amount()
  dp[index(2)] = dp[index(1)]
  chmax(dp[index(2)], dp[index(0)]+10)
  chmin(dp[index(2)], dp[index(1)])
doAssert calls == 9
doAssert dp == [1, 6, 6]
when defined(naclTraceDP):
  doAssert log.updates.len == 3 and log.omitted == 1
  doAssert log.updates[0].reads[0].key == "[1]"
  doAssert log.updates[1].reads[0].version == 1
  doAssert log.updates[2].reads[0].version == 2
  var filtered = initDPTrace(10,"[2]")
  traceDP(filtered,dp):
    dp[1] += 2
    dp[2] = dp[1]
  doAssert filtered.omitted == 1 and filtered.updates[0].reads[0].version == -1
  filtered.invalidateDP()
  traceDP(filtered,dp):
    dp[2] = dp[2]
  doAssert filtered.updates[1].reads[0].version == -1
  filtered.traceUpdate("[2]","8","9",[("[2]","8")])
  doAssert filtered.updates[2].reads[0].version == 2
