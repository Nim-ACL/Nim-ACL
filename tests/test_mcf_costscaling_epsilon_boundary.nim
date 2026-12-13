discard """
  cmd: "nim cpp -r $file"
"""

import atcoder/extra/graph/mcf_costscaling

proc check[scaling: static[int]]() =
  block:
    var graph = initMCFCostScaling[int,int64,scaling,20](2)
    graph.addEdge(0,1,0,high(int64) div 3)
    doAssert graph.solve() == 0
  block:
    var graph = initMCFCostScaling[int,int64,scaling,20](2)
    graph.addEdge(0,1,1,5)
    graph.addEdge(0,1,1,2)
    graph.addSupply(0,1)
    graph.addDemand(1,1)
    doAssert graph.solve() == 2
  block:
    var graph = initMCFCostScaling[int,int64,scaling,20](2)
    graph.addEdge(0,1,1,0)
    graph.addSupply(0,1)
    graph.addDemand(1,1)
    doAssert graph.solve() == 0
check[1]()
check[2]()
