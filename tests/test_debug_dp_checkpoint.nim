import atcoder/extra/debug/[dp_trace, execution_trace]

var dp = [0, 0, 0]
when defined(naclTraceDP):
  var trace = initDPTrace(3)
for i in 1..2:
  traceDP(trace, dp):
    dp[i] = dp[i-1] + i
  checkpointDP(trace, i, "total", dp[i])
checkpointDP(trace, 3, "total", dp[2])
checkpointDP(trace, 4, "total", dp[2])
doAssert dp == [0, 1, 3]
when defined(naclTraceDP):
  doAssert trace.checkpoints.len == 3
  doAssert trace.checkpoints[0].step == 1
  doAssert trace.checkpoints[0].event == 1
  doAssert trace.checkpoints[1].value == "3"
  doAssert trace.omittedCheckpoints == 1
  let exported = trace.exportExecution()
  doAssert exported.checkpoints == trace.checkpoints
  doAssert exported.omittedCheckpoints == 1
