when defined(inspectWitness):
  include atcoder/extra/graph/mincostflow_lowerbound
else:
  import atcoder/extra/graph/[mincostflow_lowerbound,mincostflow_generalized]
  import std/options

type Edge = tuple[u,v,lo,hi,cost:int]

proc profile(edges: seq[Edge], n,s,t:int): seq[int] =
  var balances = newSeq[int](n)
  var best = newSeq[int](1)
  best[0] = int.high
  proc visit(i,cost:int) =
    if i == edges.len:
      for u in 0..<n:
        if u != s and u != t and balances[u] != 0: return
      let flow = balances[s]
      if flow < 0 or balances[t] != -flow: return
      if flow >= best.len:
        let previousLen = best.len
        best.setLen(flow+1)
        for k in previousLen..<best.len: best[k] = int.high
      best[flow] = min(best[flow],cost)
    else:
      let e = edges[i]
      for amount in e.lo..e.hi:
        balances[e.u] += amount
        balances[e.v] -= amount
        visit(i+1,cost+amount*e.cost)
        balances[e.u] -= amount
        balances[e.v] += amount
  visit(0,0)
  best

proc graphOf[I](edges: seq[Edge], n:int): MinCostFlowLowerBound[I,I] =
  result = initMinCostFlowLowerBound[I,I,GRAPHTYPE_POSITIVEEDGE](n)
  for e in edges:
    result.add_edge(e.u,e.v,I(e.lo),I(e.hi),I(e.cost))

proc check[I](edges: seq[Edge], n:int) =
  let s=0
  let t=n-1
  let best=profile(edges,n,s,t)
  var g=graphOf[I](edges,n)
  let feasible=best[^1]!=int.high
  doAssert g.can_flow(s,t)==feasible, $edges
  let curve=g.slope(s,t)
  doAssert curve.isSome==feasible, $edges
  doAssert g.can_flow(s,t)==feasible, $edges
  var endpoint=graphOf[I](edges,n)
  let maximum=endpoint.max_flow(s,t)
  doAssert maximum.isSome==feasible, $edges
  if not feasible: return
  let points=curve.get
  var start=0
  while best[start]==int.high: inc start
  doAssert (int(points[0][0]),int(points[0][1]))==(start,best[start]), $(edges,points,best)
  doAssert (int(maximum.get[0]),int(maximum.get[1]))==(best.high,best[^1]), $(edges,maximum,best)
  doAssert points[^1]==maximum.get
  var priorMarginal=int.low
  for i in 1..<points.len:
    let (lo,base)=(int(points[i-1][0]),int(points[i-1][1]))
    let (hi,cost)=(int(points[i][0]),int(points[i][1]))
    doAssert lo < hi and (cost-base) mod (hi-lo)==0
    let marginal=(cost-base) div (hi-lo)
    doAssert priorMarginal < marginal
    priorMarginal=marginal
    for k in lo..hi: doAssert best[k]==base+(k-lo)*marginal, $(edges,points,best)
  when defined(inspectWitness):
    var witness: seq[I]
    discard g.boundedCostSlope(s,t,witness,true)
    doAssert witness.len==edges.len
    var balance = newSeq[int](n)
    var actual = 0
    for i,e in edges:
      let f=int(witness[i])
      doAssert f in e.lo..e.hi
      balance[e.u]+=f
      balance[e.v]-=f
      actual+=f*e.cost
    doAssert balance[s]==best.high and balance[t]== -best.high
    for v in s+1..<t: doAssert balance[v]==0
    doAssert actual==best[^1], $(edges,witness,best)

let example: seq[Edge] = @[(0,2,1,1,4),(0,1,0,1,2),(1,2,0,1,3)]
when defined(baseline):
  var original=graphOf[int](example,3)
  let actual=original.max_flow(0,2)
  echo "Expected ", (2,9), "; actual ", actual
  doAssert actual.get==(2,9), "fixed flow cost was not included"
else:
  check[int](example,3)
  check[int8](example,3)
  check[int8](@[(0,1,0,2,-1)],2)
  check[int8](@[(0,3,1,2,3),(1,2,1,1,-7),(2,1,1,1,2)],4)
  check[int8](@[(0,1,0,2,0),(0,1,0,2,3),(1,0,0,1,-4)],2)
  check[int8](@[(1,2,1,1,0)],4)
  check[int8](@[(1,2,0,1,-4),(2,1,0,1,-1)],4)
  check[int8](@[],3)
  when not defined(release):
    var g=graphOf[int8](@[],2)
    var rejected=false
    try: g.add_edge(0,0,0,1,0)
    except AssertionDefect: rejected=true
    doAssert rejected
  var random=0x75325'u32
  proc pick(n:int):int =
    random=random*1664525'u32+1013904223'u32
    int((random shr 16) mod uint32(n))
  for j in 0..<720:
    let n=2+pick(3)
    var edges:seq[Edge]
    for k in 0..<pick(7):
      let u=pick(n)
      var v=pick(n-1)
      if v>=u: inc v
      let lo=pick(2)
      edges.add((u,v,lo,lo+pick(3),pick(7)-3))
    check[int](edges,n)
    check[int8](edges,n)
  echo "720 enumerated graphs, eight directed controls and both integer widths"
