import atcoder/extra/graph/maxflow_lowerbound

type Bounds = tuple[lo, hi: int]
const ranges: array[6, Bounds] = [(0,0),(0,1),(0,2),(1,1),(1,2),(2,2)]
for a in ranges:
  for b in ranges:
    for c in ranges:
      var expected: bool
      for x in a.lo..a.hi:
        for y in b.lo..b.hi:
          for z in c.lo..c.hi:
            if x == y and y == z: expected = true
      for buildCalls in 0..2:
        var graph = initMaxFlowLowerBound[int](3)
        graph.add_edge(0,1,a.lo,a.hi)
        graph.add_edge(1,2,b.lo,b.hi)
        graph.add_edge(2,0,c.lo,c.hi)
        for iteration in 0..<buildCalls:
          graph.build()
        doAssert graph.can_flow() == expected
var line = initMaxFlowLowerBound[int](2)
line.add_edge(0,1,1,1)
line.build()
doAssert line.can_flow(0,1)
