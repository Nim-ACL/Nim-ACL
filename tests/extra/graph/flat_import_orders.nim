when defined(lowerFirst):
  import atcoder/extra/graph/mincostflow_lowerbound
  import atcoder/maxflow
  import atcoder/extra/graph/mincostflow_generalized
else:
  import atcoder/extra/graph/mincostflow_generalized
  import atcoder/maxflow
  import atcoder/extra/graph/mincostflow_lowerbound
import std/options

proc verify[Cap, Cost]() =
  var capacity = initMaxFlow[Cap](3)
  let a = capacity.add_edge(0, 1, Cap(1))
  discard capacity.add_edge(1, 2, Cap(1))
  doAssert capacity.flow(0, 2, Cap(1)) == Cap(1)
  doAssert capacity.get_edge(a).flow == Cap(1)

  var separate = initMCFGraph[Cap, Cost, GRAPHTYPE_POSITIVEEDGE](2)
  discard separate.add_edge(0, 1, Cap(1), Cost(2))
  doAssert separate.flow(0, 1, Cap(1)) == (Cap(1), Cost(2))

  var lower = initMinCostFlowLowerBound[Cap, Cost, GRAPHTYPE_POSITIVEEDGE](3)
  lower.add_edge(0, 1, Cap(1), Cap(1), Cost(0))
  lower.add_edge(1, 2, Cap(0), Cap(1), Cost(0))
  lower.build()
  doAssert lower.can_flow(0, 2)
  doAssert not lower.can_flow()
  doAssert not lower.can_flow(2, 0)
  lower.add_edge(2, 0, Cap(0), Cap(1), Cost.high)
  doAssert lower.can_flow()
  var legacy = initMinCostFlowLowerBound[Cap, Cost, GRAPHTYPE_POSITIVEEDGE](2)
  legacy.add_edge(0, 1, Cap(0), Cap(1), Cost(2))
  doAssert legacy.max_flow(0, 1).get == (Cap(1), Cost(2))

verify[int, int]()
verify[int8, int8]()
echo "typed overloads and capacity checks agree"
