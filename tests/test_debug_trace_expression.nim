import atcoder/extra/debug/dp_trace
var dp = [1,2]
proc chmax(x:var int,y:int):bool =
  if x < y:
    x = y
    return true
when defined(naclTraceDP):
  var log = initDPTrace()
traceDP(log,dp):
  if chmax(dp[0],5):
    when defined(naclTraceDP): log.invalidateDP()
    dp[1] = dp[0]
doAssert dp == [5,5]
when defined(naclTraceDP):
  doAssert log.updates.len == 1
  doAssert log.updates[0].reads[0].version == -1
