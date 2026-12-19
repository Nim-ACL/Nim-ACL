import atcoder/extra/graph/[mincostflow_lowerbound,mincostflow_generalized]
import std/options

type Edge = tuple[u,v,low,high,cost:int]
let arcs:seq[Edge] = @[
  (1,2,1,1,4), # fixed flow
  (2,1,0,1,5), # chosen by the demand phase
  (0,1,0,1,6),
  (2,3,0,1,0),
  (0,3,0,1,3), # old early settlement of the sink
  (3,4,0,1,0)  # common bottleneck
]
var best = [int.high,int.high]
var balance:array[5,int]
proc enumerate(i,score:int) =
  if i==arcs.len:
    for v in 1..3:
      if balance[v]!=0: return
    let f=balance[0]
    if f in 0..1 and balance[4]== -f: best[f]=min(best[f],score)
  else:
    let (u,v,l,h,c)=arcs[i]
    for f in l..h:
      balance[u]+=f
      balance[v]-=f
      enumerate(i+1,score+f*c)
      balance[u]-=f
      balance[v]+=f
enumerate(0,0)
doAssert best==[9,10]
var g=initMinCostFlowLowerBound[int,int,GRAPHTYPE_POSITIVEEDGE](5)
for (u,v,l,h,c) in arcs: g.add_edge(u,v,l,h,c)
doAssert g.max_flow(0,4).get==(1,10)
doAssert g.slope(0,4).get== @[(0,9),(1,10)]
echo "repaired public endpoint and slope match the independent oracle"
