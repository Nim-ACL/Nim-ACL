import atcoder/extra/graph/[mincostflow_lowerbound,mincostflow_generalized]
import std/options

template boundary(Cap,Cost:typedesc) =
  block:
    var graph=initMinCostFlowLowerBound[Cap,Cost,GRAPHTYPE_POSITIVEEDGE](2)
    graph.add_edge(0,1,Cap(1),Cap(1),Cost(0))
    graph.add_edge(1,0,Cap(0),Cap(1),Cost.high)
    graph.build()
    doAssert graph.can_flow(), "cost sentinel made a feasible circulation disappear"
    doAssert graph.can_flow() and graph.can_flow(0,1)
    var terminal=initMinCostFlowLowerBound[Cap,Cost,GRAPHTYPE_POSITIVEEDGE](2)
    terminal.add_edge(0,1,Cap(1),Cap(1),Cost.low)
    doAssert terminal.can_flow(0,1)
    doAssert not terminal.can_flow()
    doAssert not terminal.can_flow(1,0)
    terminal.build()
    terminal.add_edge(1,0,Cap(0),Cap(1),Cost.high)
    doAssert terminal.can_flow()
boundary(int,int)
when not defined(baseline): boundary(int8,int8)

when not defined(baseline):
  # All 64 short lower/upper bound configurations with an independent
  # enumerator over the original edges.
  for bounds in 0..<64:
    let low01=bounds and 1
    let low12=(bounds shr 1) and 1
    let low20=(bounds shr 2) and 1
    let high01=low01+((bounds shr 3) and 1)
    let high12=low12+((bounds shr 4) and 1)
    let high20=low20+((bounds shr 5) and 1)
    var circulation, forward, reverse=false
    for a in low01..high01:
      for b in low12..high12:
        for c in low20..high20:
          circulation = circulation or (a==b and b==c)
          forward = forward or (a==b and a>=c)
          reverse = reverse or (a==b and a<=c)
    var graph=initMinCostFlowLowerBound[int8,int8,GRAPHTYPE_POSITIVEEDGE](3)
    graph.add_edge(0,1,int8(low01),int8(high01),int8.high)
    graph.add_edge(1,2,int8(low12),int8(high12),int8.low)
    graph.add_edge(2,0,int8(low20),int8(high20),int8.high)
    doAssert graph.can_flow()==circulation
    doAssert graph.can_flow(0,2)==forward
    doAssert graph.can_flow(2,0)==reverse
  var ordinary=initMinCostFlowLowerBound[int,int,GRAPHTYPE_POSITIVEEDGE](2)
  ordinary.add_edge(0,1,0,1,2)
  doAssert ordinary.can_flow(0,1)
  doAssert ordinary.max_flow(0,1).get == (1,2)
echo "Lower-bounded feasibility agreed with capacity-only oracle"
