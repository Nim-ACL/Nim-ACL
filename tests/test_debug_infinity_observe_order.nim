import atcoder/extra/debug/[graph_trace, seg_trace]
import atcoder/extra/graph/graph_template
import atcoder/segtree

var evaluations: string
proc observe(arg, value: string): string =
  evaluations.add arg
  value

var g = initGraph(1, int8)
proc op(a, b: int8): int8 = max(a, b)
proc e(): int8 = int8.low
var tree = initSegTree[int8](@[1'i8], op, e)

when defined(naclTraceGraph) or defined(naclTraceAll):
  var graphLog = initExecutionTrace(100)
  traceGraph(graphLog, g):
    graphObserve(observe("k", "graph/start"), observe("i", "dist[0]"),
      observe("b", ""), observe("a", "63"))
  doAssert evaluations == "kiba"
  doAssert graphLog.events[^1].after == "63"
  doAssert graphLog.events[^1].valueHint == "int:63"
  evaluations = ""
  var other = initExecutionTrace(10)
  traceGraph(graphLog, g):
    graphFinal(other, 0, "127")
  doAssert other.events[0].valueHint == ""
  var capped = initExecutionTrace(0)
  traceGraph(capped, g):
    graphObserve(observe("k", "graph/start"), observe("i", "dist[0]"),
      observe("b", ""), observe("a", "63"))
  doAssert evaluations == ""
  doAssert capped.omitted > 0
else:
  traceGraph(graphLog, g):
    graphObserve(observe("k", "graph/start"), observe("i", "dist[0]"),
      observe("b", ""), observe("a", "63"))
  doAssert evaluations == ""

when defined(naclTraceDS) or defined(naclTraceAll):
  var segLog = initExecutionTrace(20)
  traceSeg(segLog, tree):
    segOperation(tree, "manual")
    segObserve(tree, observe("k", "ds/result"), observe("i", "queryResult"),
      before=observe("b", ""), after=observe("a", "63"))
  doAssert evaluations == "kiba"
  doAssert segLog.events[^1].after == "63"
  doAssert segLog.events[^1].valueHint == "int:63"
  evaluations = ""
  var cappedSeg = initExecutionTrace(3)
  traceSeg(cappedSeg, tree):
    segOperation(tree, "manual")
    segObserve(tree, observe("k", "ds/result"), observe("i", "queryResult"),
      before=observe("b", ""), after=observe("a", "63"))
  doAssert evaluations == ""
  doAssert cappedSeg.events.len == 3 and cappedSeg.limitReached
else:
  traceSeg(segLog, tree):
    segOperation(tree, "manual")
    segObserve(tree, observe("k", "ds/result"), observe("i", "queryResult"),
      before=observe("b", ""), after=observe("a", "63"))
  doAssert evaluations == ""

echo "observe evaluation order, cap, named API, and scope PASS"
