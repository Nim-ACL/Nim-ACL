import atcoder/extra/other/inf
import atcoder/extra/debug/[dp_trace, graph_trace, seg_trace]
import atcoder/extra/graph/[graph_template,dijkstra]
import atcoder/segtree
when defined(naclTraceDP) and defined(naclTraceGraph) and defined(naclTraceDS):
  import atcoder/extra/debug/execution_trace
  import std/sequtils
  type Custom = object
    value: int

  static:
    doAssert traceNumberHint(int8) == "int:63"
    doAssert traceNumberHint(int16) == "int:16383"
    doAssert traceNumberHint(int32) == "int:1073741823"
    doAssert traceNumberHint(int64) == "int:4611686018427387903"
    doAssert traceNumberHint(uint8) == "uint:127"
    doAssert traceNumberHint(uint16) == "uint:32767"
    doAssert traceNumberHint(uint32) == "uint:2147483647"
    doAssert traceNumberHint(uint64) == "uint:9223372036854775807"
    doAssert traceNumberHint(float32) == "float"
    doAssert traceNumberHint(float64) == "float"
    doAssert traceNumberHint(string) == "text"
    doAssert traceNumberHint(Custom) == "unknown"

  proc dpRun(bug: bool): ExecutionTrace =
    var
      dp: array[2, array[3, int64]]
      t = initDPTrace()
    traceDP(t, dp):
      dp[0][0] = int64.inf - 1
      dp[0][1] = int64.inf
      dp[0][2] = -int64.inf
      dp[1][0] = candidateDP(dp[0][1]+int64(ord(bug)))
      dp[1][1] = dp[0][0]
    checkpointDP(t, 1, "answer", dp[1][0], "[1][0]")
    doAssert dp[1][0] == int64.inf + int64(ord(bug))
    exportExecution(t)

  let good = dpRun(false)
  let bad = dpRun(true)
  doAssert good.events[1].after == $int64.inf
  doAssert good.events[1].valueHint == "int:4611686018427387903"
  doAssert good.events[3].candidateHint == good.events[3].valueHint
  doAssert good.events[3].reads[0].valueHint == good.events[3].valueHint
  doAssert good.checkpoints[0].value != bad.checkpoints[0].value
  good.saveExecution("dp-good.json")
  bad.saveExecution("dp-bad.json")

  var
    small: array[3, int8]
    unsigned: array[3, uint64]
    real: array[4, float64]
    text: array[1, string]
    mixed = initDPTrace()
  traceDP(mixed,(small,unsigned,real,text)):
    small[0]=int8.inf-1
    small[1]=int8.inf
    small[2]= -int8.inf
    unsigned[0]=uint64.inf-1
    unsigned[1]=uint64.inf
    unsigned[2]=uint64.high
    real[0]=Inf
    real[1]=NegInf
    real[2]=NaN
    real[3]=1e300
    text[0]="inf"
  doAssert mixed.updates[0].valueHint=="int:63"
  doAssert mixed.updates[4].valueHint=="uint:9223372036854775807"
  doAssert mixed.updates[6].valueHint=="float"
  doAssert mixed.updates[^1].valueHint=="text"
  exportExecution(mixed).saveExecution("mixed.json")

  var graph = initGraph(5, int32)
  graph.addEdge(0, 1, int32.inf-1)
  graph.addEdge(0, 2, 1'i32)
  var graphLog=initExecutionTrace(100)
  traceGraph(graphLog, graph):
    var dist=graph.dijkstra(0)
    doAssert dist[1]==int32.inf-1 and dist[3]==int32.inf
    for v in 0..<4:graphFinal(graphLog,v,dist[v])
  doAssert graphLog.checkpoints[3].value == $int32.inf
  doAssert graphLog.checkpoints[3].valueHint=="int:1073741823"
  graphLog.saveExecution("graph.json")

  proc op(a,b:int8):int8=max(a,b)
  proc e():int8=int8.low
  var tree=initSegTree[int8](70,op,e)
  var treeLog=initExecutionTrace(4000)
  traceSeg(treeLog,tree):
    tree[1]=int8.inf
    doAssert tree.prod(0..<70)==int8.inf
    doAssert tree.max_right(0,proc(x:int8):bool=true)==70
  let results=treeLog.events.filterIt(it.kind=="ds/result")
  doAssert results.len==2
  doAssert results[0].after=="63" and results[0].valueHint=="int:63"
  doAssert results[1].after=="70" and results[1].valueHint=="text"
  treeLog.saveExecution("seg.json")
  echo "typed infinity metadata and unchanged raw values PASS"
else:
  echo "trace disabled"
