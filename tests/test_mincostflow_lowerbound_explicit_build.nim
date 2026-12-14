import atcoder/extra/graph/[mincostflow_lowerbound, mincostflow_generalized]

for first in 0..3:
  for second in 0..3:
    for returnCap in 0..3:
      var f = initMinCostFlowLowerBound[int, int, GRAPHTYPE_POSITIVEEDGE](2)
      f.add_edge(0, 1, first, first, 1)
      f.build()
      f.add_edge(1, 0, second, second + returnCap, 2)
      f.build()
      f.build()
      var feasible = false
      for reverseFlow in second..(second + returnCap):
        feasible = feasible or reverseFlow == first
      doAssert f.can_flow() == feasible
