import atcoder/extra/graph/[mincostflow_lowerbound, mincostflow_generalized]

# The previous return-edge limit used this caller-provided sentinel.
proc inf(T: typedesc[int]): int = high(int) div 2

for cap in 0..2:
  for lowLeft in 0..2:
    for lowRight in 0..2:
      for source in [0,2]:
        let sink = 2 - source
        var f = initMinCostFlowLowerBound[int,int,GRAPHTYPE_POSITIVEEDGE](3)
        f.add_edge(0, 1, lowLeft, 2, 0)
        f.add_edge(1, 2, lowRight, 2, 0)
        f.add_edge(2, 0, 0, cap, 0)
        var expected = false
        for left in lowLeft..2:
          for right in lowRight..2:
            for back in 0..cap:
              if left == right and (if source == 0: left >= back else: back >= left):
                expected = true
        doAssert f.can_flow(source, sink) == expected

let required = high(int) div 10 + 1
var f = initMinCostFlowLowerBound[int,int,GRAPHTYPE_POSITIVEEDGE](2)
f.add_edge(0, 1, required, required, 0)
doAssert f.can_flow(0, 1)
