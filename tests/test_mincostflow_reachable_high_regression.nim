discard """
  cmd: "nim cpp -r $file"
"""

import atcoder/mincostflow

# The only edge into the sink has capacity 1, defining the oracle.
# On the second search, vertex 1 can be reached at exactly high(int).
# Its edge to a vertex already reachable at distance 0 is dominated.
var graph = initMCFGraph[int, int](5)
graph.add_edge(0, 1, 1, 0)
graph.add_edge(1, 4, 1, 1)
graph.add_edge(0, 2, 1, 0)
graph.add_edge(0, 3, 1, high(int) - 1)
graph.add_edge(3, 1, 1, 1)
let dominated = graph.add_edge(1, 2, 1, high(int))

doAssert graph.slope(0, 4, 2) == @[(0, 0), (1, 1)]
doAssert graph.get_edge(dominated).flow == 0
