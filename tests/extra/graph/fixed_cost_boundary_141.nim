import atcoder/extra/graph/[mincostflow_lowerbound,mincostflow_generalized]
import std/options
type G = MinCostFlowLowerBound[int8,int8]
proc graph(): G = initMinCostFlowLowerBound[int8,int8,GRAPHTYPE_POSITIVEEDGE](6)
proc fixed(g:var G, src,dst, amount,cost:int8) =
  g.add_edge(int(src),int(dst),amount,amount,cost)
when defined(reducedBoundary):
  var g=graph()
  g.fixed(1,2,1,-20)
  g.add_edge(2,1,0,1,20)
  g.add_edge(3,2,0,1,120)
  g.add_edge(0,5,0,1,1)
  doAssert g.can_flow(0,5)
  let observed=g.max_flow(0,5)
  echo "reduced boundary expected (1, 1), actual ", observed
  doAssert observed.get==(1'i8,1'i8)
else:
  block:
    var g=graph()
    g.fixed(1,2,1,100)
    g.fixed(2,3,1,100)
    g.fixed(3,4,1,-100)
    g.fixed(4,1,1,-100)
    doAssert g.can_flow(0,5)
    doAssert g.slope(0,5).get== @[(0'i8,0'i8)]
  block:
    var g=graph()
    g.fixed(1,2,2,100)
    g.fixed(2,1,2,-100)
    doAssert g.can_flow(0,5)
    doAssert g.max_flow(0,5).get==(0'i8,0'i8)
  block:
    var g=graph()
    g.fixed(1,2,2,100)
    g.fixed(2,1,2,0)
    doAssert g.can_flow(0,5)
    var outside=false
    try: discard g.max_flow(0,5)
    except OverflowDefect as e: outside=e.msg=="lower-bound flow cost is outside Cost"
    doAssert outside
  block:
    var g=graph()
    g.fixed(1,2,2,-100)
    g.fixed(2,1,2,0)
    g.add_edge(0,5,0,1,100)
    doAssert g.can_flow(0,5)
    doAssert g.max_flow(0,5).get==(1'i8,-100'i8)
    var outside=false
    try: discard g.slope(0,5)
    except OverflowDefect as e: outside=e.msg=="lower-bound flow cost is outside Cost"
    doAssert outside
  block:
    # Three near-2^126 products exceed signed int128 before cancellation.
    var g=initMinCostFlowLowerBound[int64,int64,GRAPHTYPE_POSITIVEEDGE](8)
    for u in [2,4,6]: g.add_edge(u,u+1,int64.high,int64.high,int64.high)
    for u in [2,4,6]: g.add_edge(u+1,u,int64.high,int64.high,-int64.high)
    doAssert g.max_flow(0,1).get==(0'i64,0'i64)
  echo "Intermediate sum, product cancellation, and proposed output-range behavior verified"
