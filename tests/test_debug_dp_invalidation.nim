import atcoder/extra/debug/dp_trace
var a = [1,0]
var aLong = [2,0]
var b = [3,0]
when defined(naclTraceDP):
  var trace = initDPTrace(20)
traceDP(trace,(a,aLong,b)):
  a[0] = 4
  aLong[0] = 5
  b[0] = 6
let alias = addr a[0]
alias[] = 7
invalidateDP(trace,"a")
traceDP(trace,(a,aLong,b)):
  b[1] = a[0] + aLong[0] + b[0]
  a[0] = 8
  a[1] = a[0]
  aLong[1] = aLong[0]
doAssert a == [8,8] and aLong == [5,5] and b == [6,18]
when defined(naclTraceDP):
  let reads = trace.updates[3].reads
  doAssert reads[0].key == "a[0]" and reads[0].version == -1
  doAssert reads[1].key == "aLong[0]" and reads[1].version == 2
  doAssert reads[2].key == "b[0]" and reads[2].version == 3
  doAssert trace.updates[5].reads[0].version == 5
  doAssert trace.updates[6].reads[0].version == 2
invalidateDP(trace)
traceDP(trace,(a,aLong,b)):
  b[0] = a[0] + aLong[0]
when defined(naclTraceDP):
  doAssert trace.updates[^1].reads[0].version == -1
  doAssert trace.updates[^1].reads[1].version == -1
