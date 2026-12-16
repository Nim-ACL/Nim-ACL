import atcoder/internal_csr
import atcoder/extra/graph/[graph_template, static_graph, unweighted_bfs]

type CsrView = object
  data: ptr csr[int]
proc vertexCount(g: CsrView): int = g.data[].start.len - 1
iterator neighbors(g: CsrView; u: int): int =
  for i in g.data[].start[u]..<g.data[].start[u+1]:
    yield g.data[].elist[i]

type BfsAdjacencyMatrix[N: static[int]] = object
  cells: ptr array[N,array[N,bool]]
proc vertexCount[N: static[int]](g: BfsAdjacencyMatrix[N]): int = N
iterator neighbors[N: static[int]](g: BfsAdjacencyMatrix[N]; u: int): int =
  for v in 0..<N:
    if g.cells[][u][v]: yield v

const edges = [(0,1),(0,2),(1,3),(3,4)]
var standard = initGraph(6)
var adjacent = newSeq[seq[int]](6)
var staticEdges = initStaticGraph[int](6)
var cells: array[6,array[6,bool]]
let matrix = BfsAdjacencyMatrix[6](cells: addr cells)
var ordered: seq[(int,int)]
for (u,v) in edges:
  standard.addBiEdge(u,v)
  adjacent[u].add(v)
  adjacent[v].add(u)
  staticEdges.addBiEdge(u,v,1)
  cells[u][v] = true
  cells[v][u] = true
  ordered.add((u,v))
  ordered.add((v,u))
staticEdges.build()
var compressed = initCSR(6, ordered)
let view = CsrView(data: addr compressed)
let expected = @[0,1,1,2,3,-1]
doAssert bfsDistances(standard,0) == expected
doAssert bfsDistances(adjacent,0) == expected
doAssert bfsDistances(staticEdges,0) == expected
doAssert bfsDistances(view,0) == expected
doAssert bfsDistances(matrix,0) == expected

# The views read the original storage. BFS neither normalizes nor clones it.
cells[4][5] = true
doAssert bfsDistances(matrix,0) == @[0,1,1,2,3,4]
doAssert bfsDistances(view,5) == @[-1,-1,-1,-1,-1,0]
