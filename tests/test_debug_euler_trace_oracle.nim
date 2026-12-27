import std/random
import atcoder/extra/graph/[graph_template,euler_tour]
import atcoder/extra/tree/tree_diameter
import atcoder/extra/debug/tree_trace
var rng=initRand(373)
for k in 0..<300:
  let n=rng.rand(1..20)
  var g=initGraph(n)
  var parent=newSeq[int](n)
  parent[0]= -1
  for v in 1..<n:
    parent[v]=rng.rand(0..<v)
    g.addBiEdge(v,parent[v],1)
  let tour=initEulerTour(g)
  let diameter=treeDiameter(g)
  var best=0
  for u in 0..<n:
    for v in 0..<n:
      var a,b:seq[int]
      var x=u
      while x>=0: a.add x; x=parent[x]
      x=v
      while x>=0: b.add x; x=parent[x]
      for i,y in a:
        let j=b.find(y)
        if j>=0: best=max(best,i+j); break
    var expected=0
    for v in 0..<n:
      var x=v
      while x>=0:
        if x==u: inc expected; break
        x=parent[x]
    let interval=tour.subtreeRange(u)
    doAssert interval.r-interval.l==expected
  doAssert diameter.len==best and diameter.path.len==best+1
  when defined(naclTraceGraph):
    var log=initExecutionTrace(200)
  traceTree(log,tour):
    discard tour.subtreeRange(0)
    traceTreeDiameter(diameter)
    when defined(naclTraceGraph):
      if k==0: log.saveExecution("euler.trace.json")
echo "300 tree diameter + subtree oracle PASS"
