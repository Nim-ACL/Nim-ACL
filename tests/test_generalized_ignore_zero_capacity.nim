discard """
  cmd: "nim cpp -r $file"
"""

import atcoder/extra/graph/mincostflow_generalized

proc verify(Mode: typedesc) =
  var graph = initMCFGraph[int, int, Mode](5)
  graph.add_edge(0, 1, 1, 2)
  graph.add_edge(2, 3, 1, -high(int))
  # This edge has no residual capacity. It cannot lower any potential.
  graph.add_edge(3, 4, 0, -2)
  doAssert graph.slope(0, 1, 1) == @[(0, 0), (1, 2)]
  graph.reset()
  doAssert graph.flow(0, 1) == (1, 2)

verify(GRAPHTYPE_DAG)
verify(GRAPHTYPE_GENERAL)
