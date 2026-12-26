import atcoder/extra/graph/[graph_template,dijkstra,bellman_ford]
import atcoder/extra/debug/graph_trace
import atcoder/extra/other/inf
var g=initGraph(6)
g.addEdge(0,0,0)
g.addEdge(0,2,2)
g.addEdge(0,2,0)
g.addEdge(1,2,0)
g.addEdge(2,3,1)
g.addEdge(1,3,1)
g.addEdge(3,4,int.inf-2)
when defined(naclTraceGraph):
  var log=initExecutionTrace(100)
traceGraph(log,g):
  var d=g.dijkstra(@[0,1])
  doAssert d[0]==0 and d[1]==0 and d[2]==0 and d[3]==1
  doAssert d[4]==int.inf-1 and d[5]==int.inf
  let path=d.path(3)
  doAssert path[0] in [0,1] and path[^1]==3
  var total=0
  for i in 1..<path.len:
    var w=int.inf
    for e in g[path[i-1]]:
      if e.dst==path[i]: w=min(w,e.weight)
    doAssert w!=int.inf
    total+=w
  doAssert total==d[3]
  for v in 0..<6: graphFinal(log,v,graphDistance(d[v]))
  graphPath(log,path)
when defined(naclTraceGraph):
  doAssert log.checkpoints.len==6
  var huge=initGraph(10000)
  for i in 0..<9999: huge.addEdge(i,i+1,1)
  var limited=initExecutionTrace(40)
  traceGraph(limited,huge):
    var d=huge.dijkstra(0)
    doAssert d[9999]==9999
  doAssert limited.events.len==40 and limited.limitReached
  var found=false
  var partial=false
  var vertex=false
  for e in limited.events:
    if e.kind=="graph/pop": found=true
    if e.kind=="graph/partial": partial=true
    if e.kind=="graph/vertex": vertex=true
  doAssert found and partial and vertex
var zeroOne=initGraph(5)
zeroOne.addEdge(0,2,1)
zeroOne.addEdge(1,2,0)
zeroOne.addEdge(2,3,1)
traceGraph(log,zeroOne):
  var d=zeroOne.dijkstra01(@[0,1])
  doAssert d[2]==0 and d[3]==1 and d[4]==int.inf
  let b=zeroOne.bellman_ford(@[0,1])
  doAssert b.dist== @[0,0,0,1,int.inf]
echo "graph review PASS"
