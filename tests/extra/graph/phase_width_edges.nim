import atcoder/extra/graph/[mincostflow_lowerbound,mincostflow_generalized]
import std/options

when defined(scaled64):
  let toll = 1'i64 shl 61
  var g=initMinCostFlowLowerBound[int64,int64,GRAPHTYPE_POSITIVEEDGE](6)
  g.add_edge(1,2,1,1,-toll)
  g.add_edge(2,1,0,1,toll)
  g.add_edge(3,2,0,1,7'i64 shl 60)
  g.add_edge(0,5,0,1,1)
  doAssert g.can_flow(0,5)
  let resultValue=g.max_flow(0,5)
  echo resultValue
  doAssert resultValue.get==(1'i64,1'i64)
else:
  block:
    # A zero-capacity arc retains its input cost but is never relaxed.
    var g=initMinCostFlowLowerBound[int8,int8,GRAPHTYPE_POSITIVEEDGE](4)
    g.add_edge(0,3,0,0,int8.low)
    g.add_edge(1,2,1,1,-20)
    g.add_edge(2,1,0,1,20)
    g.add_edge(0,3,0,1,1)
    doAssert g.max_flow(0,3).get==(1'i8,1'i8)
  block:
    # The first path must be partly undone through a newly usable reverse arc.
    var g=initMinCostFlowLowerBound[int8,int8,GRAPHTYPE_POSITIVEEDGE](8)
    g.add_edge(1,2,1,1,-20)
    g.add_edge(2,1,0,1,20)
    g.add_edge(0,3,0,1,0)
    g.add_edge(0,4,0,1,0)
    g.add_edge(3,5,0,1,0)
    g.add_edge(3,6,0,1,1)
    g.add_edge(4,5,0,1,1)
    g.add_edge(4,6,0,1,120)
    g.add_edge(5,7,0,1,0)
    g.add_edge(6,7,0,1,0)
    doAssert g.slope(0,7).get== @[(0'i8,0'i8),(1'i8,0'i8),(2'i8,2'i8)]
    doAssert g.max_flow(0,7).get==(2'i8,2'i8)
  echo "Zero capacity, newly usable reverse arc, and repeated potentials passed"
