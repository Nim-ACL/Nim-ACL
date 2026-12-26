import atcoder/extra/debug/[dp_trace, execution_trace]

var dp = [0, 0, 0]
var calls = 0
proc nextStep(): int =
  inc calls
  calls
proc chmax(x: var int, value: int) =
  if x < value: x = value
when defined(naclTraceDP):
  var trace = initDPTrace(20, lastUpdate=2)
traceDPRow(trace, nextStep(), dp):
  dp[1] = 4
  chmax(dp[2], dp[1]+1)
doAssert dp == [0,4,5]
when defined(naclTraceDP):
  doAssert calls == 1
  doAssert trace.checkpoints[0].sourceVersion == 0
  doAssert trace.checkpoints[1].sourceVersion == 1
  doAssert trace.checkpoints[2].sourceVersion == 2
traceDP(trace, dp):
  dp[1] = 4 # omitted write, even though the displayed value is unchanged
checkpointDPRow(trace, 2, dp, physicalPrefix="[")
when defined(naclTraceDP):
  doAssert trace.checkpoints[4].sourceVersion == -1
  doAssert trace.checkpoints[5].sourceVersion == 2
var alias = addr dp[2]
alias[] = 9
invalidateDP(trace)
checkpointDPRow(trace, 3, dp, physicalPrefix="[")
checkpointDPRow(trace, 4, dp)
doAssert dp == [0,4,9]
when defined(naclTraceDP):
  doAssert trace.checkpoints[8].sourceVersion == -1
  doAssert trace.checkpoints[8].physicalKey == "[2]"
  doAssert trace.checkpoints[11].physicalKey == ""
  doAssert trace.checkpoints[11].sourceVersion == -1
  doAssert trace.exportExecution().checkpoints == trace.checkpoints
else:
  doAssert calls == 0
