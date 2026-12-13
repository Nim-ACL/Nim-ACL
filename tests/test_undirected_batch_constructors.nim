discard """
  cmd: "nim cpp -r $file"
"""
import atcoder/extra/graph/graph_template_directed_undirected

let sources = @[0,0,2]
let destinations = @[1,2,3]
let unit = initUndirectedGraph[int](4,sources,destinations)
let weighted = initUndirectedGraph[int](4,sources,destinations,@[4,5,6])
doAssert unit[0][0].weight == 1 and unit[1][0].weight == 1
doAssert weighted[0].len == 2 and weighted[1].len == 1 and weighted[2].len == 2 and weighted[3].len == 1
doAssert weighted[0][1].dst == 2 and weighted[0][1].weight == 5
doAssert weighted[2][0].dst == 0 and weighted[2][0].weight == 5
doAssert weighted[3][0].weight == 6
