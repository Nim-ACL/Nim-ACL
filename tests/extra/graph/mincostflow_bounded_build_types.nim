import atcoder/extra/graph/[mincostflow_lowerbound, mincostflow_generalized]
when defined(SmallCapacity):
  type Capacity = int8
else:
  type Capacity = int
var g = initMinCostFlowLowerBound[Capacity, int, GRAPHTYPE_POSITIVEEDGE](2)
g.add_edge(0, 1, Capacity(0), Capacity(1), 1)
g.build()
doAssert g.can_flow(0, 1)
echo "legacy build works within public capacity width"
