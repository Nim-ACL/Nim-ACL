import atcoder/maxflow
import std/os
import atcoder/extra/graph/graph_template
import atcoder/extra/tree/[heavy_light_decomposition,doubling_lowest_common_ancestor]
import atcoder/extra/debug/[flow_trace,tree_trace]
let treePath = getTempDir() / ("nacl-tree-scope-" & $getCurrentProcessId() & ".json")
let flowPath = getTempDir() / ("nacl-flow-scope-" & $getCurrentProcessId() & ".json")
var g=initGraph(3)
g.addBiEdge(0,1,1); g.addBiEdge(1,2,1)
let h=initHeavyLightDecomposition(g)
let d=initDoublingLowestCommonAncestor(g)
doAssert h.lca(0,2)==d.lca(0,2)
var calls=0
proc value(l,r:int):int =
  inc calls
  r-l
proc plus(a,b:int):int =
  inc calls
  a+b
let off=h.query(0,2,0,value,plus)
let before=calls
traceTreeFile(h,treePath):
  doAssert h.query(0,2,0,value,plus)==off
  doAssert calls-before==before
  traceTreeCheckpoint(0,"test",off)
var a=initMaxFlow[int](2)
var b=initMaxFlow[int](2)
discard a.add_edge(0,1,3)
discard b.add_edge(0,1,4)
proc run():int =
  traceFlowFile(a,flowPath):
    doAssert b.flow(0,1)==4
    return a.flow(0,1)
doAssert run()==3
when defined(naclTraceGraph):
  import std/json
  let t=parseFile(flowPath)
  var results=0
  for e in t["events"]:
    if e["kind"].getStr=="flow/result":
      inc results
      doAssert e["after"].getStr=="3"
  doAssert results==1
  let u=parseFile(treePath)
  doAssert u["checkpoints"].len==1
  removeFile(treePath)
  removeFile(flowPath)
echo "scope PASS"
