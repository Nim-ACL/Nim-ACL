import atcoder/extra/graph/mincostflow_generalized
type Arc = tuple[u,v,cap,cost:int]
proc optimum(edges:seq[Arc], n:int):seq[int] =
  var balances=newSeq[int](n)
  var best=newSeq[int](1)
  best[0]=int.high
  proc enumerate(i,c:int) =
    if i==edges.len:
      for v in 1..<n-1:
        if balances[v]!=0: return
      let f=balances[0]
      if f<0 or balances[n-1]!= -f: return
      if f>=best.len:
        let old=best.len
        best.setLen(f+1)
        for j in old..<best.len: best[j]=int.high
      best[f]=min(best[f],c)
    else:
      let e=edges[i]
      for f in 0..e.cap:
        balances[e.u]+=f
        balances[e.v]-=f
        enumerate(i+1,c+f*e.cost)
        balances[e.u]-=f
        balances[e.v]+=f
  enumerate(0,0)
  best
proc verify[I](edges:seq[Arc], n:int) =
  var g=initMCFGraph[I,I,GRAPHTYPE_POSITIVEEDGE](n)
  for e in edges: g.add_edge(e.u,e.v,I(e.cap),I(e.cost))
  let best=optimum(edges,n)
  let points=g.slope(0,n-1)
  doAssert points[0]==(I(0),I(0))
  doAssert points[^1]==(I(best.high),I(best[^1])), $(edges,points,best)
  for i in 1..<points.len:
    let (a,b)=(int(points[i-1].cap),int(points[i].cap))
    let (x,y)=(int(points[i-1].cost),int(points[i].cost))
    doAssert a<b and (y-x) mod (b-a)==0
    for f in a..b: doAssert best[f]==x+(f-a)*((y-x) div (b-a)), $(edges,points,best)
  var actual=0
  for edge in g.edges: actual+=int(edge.flow)*int(edge.cost)
  doAssert actual==best[^1]
verify[int8](@[(0,1,1,8),(0,2,1,1),(2,1,1,1),(1,3,2,1),(2,3,1,8)],4)
verify[int8](@[(0,1,1,0),(0,2,1,0),(3,5,1,0),(4,5,1,0),(1,3,1,0),
              (1,4,1,1),(2,3,1,1),(2,4,1,10)],6)
var rng=19601'u32
proc next(n:int):int =
  rng=rng*1664525'u32+1013904223'u32
  int((rng shr 16) mod uint32(n))
for k in 0..<160:
  var edges:seq[Arc]
  for i in 0..<7:
    let u=next(4)
    var v=next(3)
    if v>=u: inc v
    edges.add((u,v,next(3),next(7)))
  verify[int8](edges,4)
  verify[int](edges,4)
echo "162 graphs: stale entries, reversal and enumerated optimum"
