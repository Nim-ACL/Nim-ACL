discard """
  cmd: "nim cpp -r $file"
"""

import atcoder/mincostflow

var graph = initMCFGraph[int, int](3)
graph.add_edge(0, 1, 2, 0)
# Vertex 1 gets the same negative potential as 0. This edge's exact
# reduced cost is high(int) on both augmentations and is never used.
let expensive = graph.add_edge(0, 1, 1, high(int))
graph.add_edge(0, 2, 1, 1)
graph.add_edge(0, 2, 1, 1)
doAssert graph.slope(0, 2, 2) == @[(0, 0), (2, 2)]
doAssert graph.get_edge(expensive).flow == 0
