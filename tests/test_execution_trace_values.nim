import atcoder/extra/debug/execution_trace

var calls = 0
proc sample(): tuple[value:int, payload:seq[int]] =
  inc calls
  (calls,@[1,2,3])
when defined(naclTraceAll):
  var trace = initExecutionTrace(8)
let value = traceValue(trace,sample())
doAssert calls == 1
doAssert value.payload == @[1,2,3]
traceInvariant(trace,value.value == 1)
when defined(naclTraceAll):
  doAssert trace.events.len == 2
  doAssert trace.events[0].key == "sample()"
  doAssert trace.events[1].kind == "invariant"
  doAssert trace.events[1].after == "true"
  trace.saveExecution("work/values.json")
