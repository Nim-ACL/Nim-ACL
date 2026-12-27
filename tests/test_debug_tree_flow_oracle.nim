import std/[random, algorithm, sequtils]
import atcoder/extra/graph/graph_template
import atcoder/extra/tree/[heavy_light_decomposition,doubling_lowest_common_ancestor]
import atcoder/extra/debug/[tree_trace,flow_trace]
import atcoder/[maxflow,mincostflow]
var rng=initRand(372026)
for trial in 0..<300:
  let n=rng.rand(1..20)
  var p=newSeq[int](n)
  p[0]= -1
  var g=initGraph(n)
  for v in 1..<n:
    p[v]=rng.rand(0..<v)
    g.addBiEdge(p[v],v,1)
  let h=initHeavyLightDecomposition(g)
  let d=initDoublingLowestCommonAncestor(g)
  when defined(naclTraceGraph):
    var log=initExecutionTrace(1000)
  for q in 0..<30:
    let u=rng.rand(0..<n)
    let v=rng.rand(0..<n)
    var a,b:seq[int]
    var x=u
    while x>=0: a.add x; x=p[x]
    x=v
    while x>=0: b.add x; x=p[x]
    var l=u
    for z in a:
      if z in b: l=z; break
    var path:seq[int]
    for z in a:
      if z==l: break
      path.add z
    path.add l
    var tail:seq[int]
    for z in b:
      if z==l: break
      tail.add z
    tail.reverse
    path.add tail
    traceTree(log,h):
      doAssert h.lca(u,v)==l
      doAssert h.dist(u,v)==path.len-1
      for edge in [false,true]:
        var seen:seq[int]
        let collect=proc(a,b:int)=
          for i in a..<b: seen.add h.rev[i]
        h.add(u,v,collect,edge)
        var expected=path.filterIt(not edge or it!=l)
        expected.sort; seen.sort
        doAssert seen==expected
    traceTree(log,d):
      doAssert d.lca(u,v)==l
      doAssert d.dist(u,v)==path.len-1
echo "tree: 9000 query pairs"
type Arc=tuple[u,v,c,w:int]
proc cutOracle(n:int, arcs:seq[Arc]):int =
  result=int.high
  for mask in 0..<(1 shl n):
    if (mask and 1)==0 or (mask and (1 shl (n-1)))!=0: continue
    var c=0
    for e in arcs:
      if ((mask shr e.u) and 1)==1 and ((mask shr e.v) and 1)==0: c+=e.c
    result=min(result,c)
proc costOracle(n:int,arcs:seq[Arc],limit:int):tuple[cap,cost:int] =
  var best=(-1,int.high)
  var balance=newSeq[int](n)
  proc rec(i,cost:int) =
    if i==arcs.len:
      for j in 1..<n-1:
        if balance[j]!=0: return
      let f=balance[0]
      if f>=0 and f<=limit and balance[n-1]== -f and (f>best[0] or (f==best[0] and cost<best[1])): best=(f,cost)
      return
    let e=arcs[i]
    for f in 0..e.c:
      balance[e.u]+=f; balance[e.v]-=f
      rec(i+1,cost+f*e.w)
      balance[e.u]-=f; balance[e.v]+=f
  rec(0,0)
  best
for trial in 0..<500:
  let n=rng.rand(2..5)
  var arcs:seq[Arc]
  var mf=initMaxFlow[int](n)
  var mc=initMinCostFlow[int,int](n)
  for i in 0..<rng.rand(0..7):
    let e=(rng.rand(0..<n),rng.rand(0..<n),rng.rand(0..2),rng.rand(0..5))
    arcs.add e
    discard mf.add_edge(e[0],e[1],e[2])
    discard mc.add_edge(e[0],e[1],e[2],e[3])
  let optimum=cutOracle(n,arcs)
  let limit=rng.rand(0..4)
  when defined(naclTraceGraph):
    var log=initExecutionTrace(80)
  traceFlow(log,mf):
    let first=mf.flow(0,n-1,limit)
    doAssert first==min(limit,optimum)
    doAssert first+mf.flow(0,n-1)==optimum
    let cut=mf.min_cut(0)
    traceFlowCut(cut)
    doAssert cut[0] and not cut[n-1]
    var sum=0
    var balance=newSeq[int](n)
    for e in mf.edges:
      doAssert e.flow>=0 and e.flow<=e.cap
      balance[e.src]+=e.flow; balance[e.dst]-=e.flow
      if cut[e.src] and not cut[e.dst]: sum+=e.cap
    doAssert sum==optimum and balance[0]==optimum and balance[n-1]== -optimum
    for i in 1..<n-1: doAssert balance[i]==0
  traceFlow(log,mc):
    doAssert mc.flow(0,n-1,limit)==costOracle(n,arcs,limit)
echo "flow: 500 exhaustive cuts; mincost: 500 exhaustive assignments"
