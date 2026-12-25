import atcoder/extra/debug/dp_trace
var dp = [[0,0],[0,0]]
when defined(naclTraceDP):
  var trace = initDPTrace(limit=2,axes="*,1",firstUpdate=2,lastUpdate=5)
traceDP(trace,dp):
  dp[0][1] = 7
  dp[0][0] = 2
  dp[1][1] = dp[0][1] + dp[0][0]
  dp[0][1] = dp[1][1]
  dp[1][1] += 1
  dp[1][1] += 1
doAssert dp == [[2,9],[0,11]]
when defined(naclTraceDP):
  doAssert trace.attempted == 6 and trace.omitted == 4
  doAssert trace.limitReached and trace.updates.len == 2
  doAssert trace.updates[0].key == "[1][1]"
  doAssert trace.updates[0].reads[0].version == -1
  doAssert trace.updates[0].reads[1].version == -1
  doAssert trace.updates[1].reads[0].version == 1
  doAssert trace.exportExecution().limitReached
  var limited = initDPTrace(limit=4,firstUpdate=2,lastUpdate=2)
  limited.traceUpdate("[0]","0","1",[])
  limited.traceUpdate("[0]","1","2",[("[0]","1")])
  limited.traceUpdate("[0]","2","3",[])
  doAssert limited.attempted == 3 and limited.omitted == 2
  doAssert limited.updates[0].reads[0].version == -1
  doAssert not limited.limitReached
  # Preserve directly constructed traces from before the window option.
  var oldStyle = DPTrace(limit:1)
  traceDP(oldStyle,dp):
    dp[0][0] = 3
  doAssert oldStyle.updates.len == 1
  doAssert oldStyle.updates[0].after == "3"
