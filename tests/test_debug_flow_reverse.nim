import atcoder/[maxflow,mincostflow]
import atcoder/extra/debug/flow_trace
let arcs = [(0,1,1,0),(0,2,1,0),(1,3,1,0),(1,4,1,1),(2,3,1,1),(3,5,1,0),(4,5,1,0),(3,1,0,0),(1,3,0,0),(2,2,0,0)]
var g=initMaxFlow[int](6)
for (u,v,c,w) in arcs: discard g.add_edge(u,v,c)
when defined(naclTraceGraph) or defined(naclTraceAll):
  var log=initExecutionTrace(4000)
traceFlow(log,g):
  doAssert g.flow(0,5)==2
  let cut=g.min_cut(0)
  traceFlowCut(cut)
  doAssert g.get_edge(2).flow==0
  doAssert g.get_edge(3).flow==1
  doAssert g.get_edge(4).flow==1
var m=initMinCostFlow[int,int](6)
for (u,v,c,w) in arcs: discard m.add_edge(u,v,c,w)
traceFlow(log,m):
  doAssert m.slope(0,5)== @[(0,0),(1,0),(2,2)]
  doAssert m.get_edge(2).flow==0
  doAssert m.get_edge(3).flow==1
  doAssert m.get_edge(4).flow==1
echo "rerouting PASS"
