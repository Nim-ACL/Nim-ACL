import atcoder/extra/debug/[dp_trace, execution_trace]

var calls = 0
proc row(): array[3, int] =
  inc calls
  [10, 20, 30]
when defined(naclTraceDP):
  var trace = initDPTrace(4)
checkpointDPRow(trace, 0, row())
checkpointDPRow(trace, 1, row(), "other/")
checkpointDPRow(trace, 2, newSeq[int]())
when defined(naclTraceDP):
  doAssert calls == 2
  doAssert trace.checkpoints.len == 4
  doAssert trace.checkpoints[0].event == 0
  doAssert trace.checkpoints[2].key == "2"
  doAssert trace.checkpoints[2].value == "30"
  doAssert trace.checkpoints[3].key == "other/0"
  doAssert trace.omittedCheckpoints == 2
  doAssert trace.exportExecution().checkpoints == trace.checkpoints
else:
  doAssert calls == 0
