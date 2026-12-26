import std/[random,options,sequtils]
import atcoder/extra/graph/[graph_template,dijkstra,unweighted_bfs,bellman_ford]
import atcoder/extra/other/inf
import atcoder/extra/debug/[graph_trace,stress_test]

type E = tuple[u,v,w:int]
type Case = tuple[n:int, edges:seq[E]]
const unreachable = int.inf
proc oracle(c:Case):seq[int] =
  var d = newSeqWith(c.n,newSeqWith(c.n,unreachable))
  for i in 0..<c.n: d[i][i]=0
  for e in c.edges: d[e.u][e.v]=min(d[e.u][e.v],e.w)
  for k in 0..<c.n:
    for i in 0..<c.n:
      for j in 0..<c.n:
        if d[i][k]!=unreachable and d[k][j]!=unreachable:
          d[i][j]=min(d[i][j],d[i][k]+d[k][j])
  result=d[0]
  for k in 0..<c.n:
    if d[0][k]!=unreachable and d[k][k]<0:
      for v in 0..<c.n:
        if d[k][v]!=unreachable: result[v] = -unreachable
proc generate(rng:var Rand,lowW,highW:int):Case =
  result.n=rng.rand(1..7)
  for i in 0..<rng.rand(0..30):
    result.edges.add (rng.rand(result.n-1),rng.rand(result.n-1),rng.rand(lowW..highW))
proc solve(c:Case,kind:int):seq[int] =
  var g=initGraph(c.n)
  var adj=newSeq[seq[int]](c.n)
  for e in c.edges:
    g.addEdge(e.u,e.v,e.w)
    adj[e.u].add e.v
  case kind
  of 0:
    result=adj.bfsDistances(0)
    for v in 0..<c.n:
      if result[v] == -1: result[v]=unreachable
  of 1:
    var d=g.dijkstra(0)
    for v in 0..<c.n: result.add d[v]
  of 2:
    var d=g.dijkstra01(0)
    for v in 0..<c.n: result.add d[v]
  else:
    result=g.bellman_ford(0).dist
for kind in 0..3:
  let lo=[1,0,0,-4][kind]
  let hi=[1,8,1,6][kind]
  let fail=stressTest(proc(rng:var Rand):Case=generate(rng,lo,hi),
    proc(c:Case):seq[int]=solve(c,kind),oracle, trials=500,seed=720'i64+kind)
  doAssert fail.isNone, $fail
  echo "oracle kind ",kind,": 500"
# Read-only implicit adjacency, compare callbacks including vertex count.
type Custom = object
  a:seq[seq[int]]
var calls:seq[int]
proc vertexCount(g:Custom):int =
  calls.add -1
  g.a.len
iterator neighbors(g:Custom,v:int):int =
  calls.add v
  for x in g.a[v]: yield x
let custom=Custom(a: @[@[1,2],@[2],newSeq[int]()])
let baseline=custom.bfsDistances(0)
let baselineCalls=calls
calls = @[]
var observed:seq[int]
when defined(naclTraceGraph):
  var log=initExecutionTrace(100)
traceGraph(log,custom):
  observed=custom.bfsDistances(0)
  for v in 0..<observed.len: graphFinal(log,v,graphDistance(observed[v],true))
doAssert observed==baseline and calls==baselineCalls
# Trace bounds and nested restoration.
when defined(naclTraceGraph):
  var g=initGraph(3)
  g.addEdge(0,1,2)
  var outer=initExecutionTrace(2)
  var inner=initExecutionTrace(100)
  traceGraph(outer,g):
    traceGraph(inner,g):
      var d=g.dijkstra(0)
      graphFinal(inner,1,graphDistance(d[1]))
    discard g.dijkstra(0)
  doAssert outer.events.len==2 and outer.omitted>0
  doAssert inner.events.anyIt(it.kind=="graph/relax")
echo "callback PASS"
