import atcoder/extra/graph/mincostflow_generalized

# The first unit takes L1-R1. The optimal two-unit flow must undo it.
var g = initMCFGraph[int, int, GRAPHTYPE_DAG](6)
for v in [1,2]: g.add_edge(0,v,1,0)
for v in [3,4]: g.add_edge(v,5,1,0)
let first = g.add_edge(1,3,1,0)
let alt1 = g.add_edge(1,4,1,1)
let alt2 = g.add_edge(2,3,1,1)
g.add_edge(2,4,1,10)
g.add_edge(0,5,0,int.low)
doAssert g.slope(0, 5) == @[(0,0),(1,0),(2,2)]
doAssert g.get_edge(first).flow == 0
doAssert g.get_edge(alt1).flow == 1 and g.get_edge(alt2).flow == 1
echo "Two-unit optimum agrees with the matching oracle and uses a residual reversal"
