discard """
  cmd: "nim cpp -r $file"
"""
import atcoder/extra/graph/mincostflow_generalized
var graph = initMCFGraph[int, int, GRAPHTYPE_POSITIVEEDGE](2)
let id = graph.add_edge(0, 1, 1, 4)
graph.set_edge(id, 3, 2)
doAssert graph.get_edge(id).cap == 3
doAssert graph.get_edge(id).cost == 2
doAssert graph.flow(0, 1) == (3, 6)
