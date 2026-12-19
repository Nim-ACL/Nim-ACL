import atcoder/extra/graph/mincostflow_generalized

# Directed acyclic graph. There are two usable paths; the zero-capacity
# diagonals cannot change the attainable flows or their costs.
template check(Cost: typedesc) =
  block:
    var graph = initMCFGraph[int, Cost, GRAPHTYPE_DAG](4)
    graph.add_edge(0, 1, 1, Cost(1))
    graph.add_edge(1, 3, 1, Cost(1))
    graph.add_edge(0, 2, 1, Cost(2))
    graph.add_edge(2, 3, 1, Cost(2))
    graph.add_edge(0, 3, 0, Cost.low)
    graph.add_edge(1, 2, 0, Cost.high)
    doAssert graph.slope(0, 3) == @[(0, Cost(0)), (1, Cost(2)), (2, Cost(6))]
    doAssert graph.get_edge(4).flow == 0 and graph.get_edge(4).cost == Cost.low
    doAssert graph.get_edge(5).flow == 0 and graph.get_edge(5).cost == Cost.high

check(int)
# The cost solver's existing Cap/Cost rule needs matched narrow integer types.
block:
  var graph = initMCFGraph[int8, int8, GRAPHTYPE_DAG](3)
  graph.add_edge(0, 1, 1, 2)
  graph.add_edge(1, 2, 1, 3)
  graph.add_edge(0, 2, 0, int8.low)
  doAssert graph.flow(0, 2) == (1'i8, 5'i8)
  doAssert graph.get_edge(2).flow == 0 and graph.get_edge(2).cost == int8.low
echo "Zero-capacity arcs do not alter any feasible flow or objective"
