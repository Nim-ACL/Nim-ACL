import std/tables
import atcoder/extra/graph/dijkstra_multi_dimensional
import atcoder/extra/other/inf

type
  State = (int, int)
  Dense = object
    dim: (int,int)
    edges: array[6, array[6, int64]]
  Sparse = object
    edges: array[6, array[6, int64]]
template P(_: typedesc[Dense] or Dense or typedesc[Sparse] or Sparse): typedesc = State
template Weight(_: typedesc[Dense] or Dense or typedesc[Sparse] or Sparse): typedesc = int64
proc id(p: State): int = 3*p[0] + p[1]
proc point(i: int): State = (i div 3, i mod 3)
iterator adj(g: Dense or Sparse, cost: int64, p: State): (int64, State) =
  for k, weight in g.edges[id(p)]:
    if weight >= 0: yield (cost + weight, point(k))

const bound = 100'i64
var dense = Dense(dim: (2,3))
var cases = 0
for salt in 0 ..< 31:
  for i in 0 ..< 6:
    for j in 0 ..< 6:
      dense.edges[i][j] = if ((i*37 + j*11 + salt*13) mod 17) < 8: -1'i64
                           else: int64((i*7 + j*23 + salt) mod 11)
  let sparse = Sparse(edges: dense.edges)
  for source in 0 ..< 6:
    for multiple in [false, true]:
      var sources = @[point(source)]
      if multiple: sources.add(point((source+2) mod 6))
      var expected = [bound,bound,bound,bound,bound,bound]
      for p in sources: expected[id(p)] = 0
      # Bellman–Ford relaxation, independent of the priority queue.
      for round in 0 ..< 5:
        let before = expected
        for i in 0 ..< 6:
          for j in 0 ..< 6:
            let weight = dense.edges[i][j]
            if weight >= 0: expected[j] = min(expected[j], before[i] + weight)
      let distances = if multiple: dijkstra(dense, sources, bound)
                      else: dijkstra(dense, sources[0], bound)
      let lookup = if multiple: dijkstra(sparse, sources, bound)
                   else: dijkstra(sparse, sources[0], bound)
      for j in 0 ..< 6:
        let p = point(j)
        doAssert distances[p[0]][p[1]] == expected[j]
        doAssert lookup.getOrDefault(p, bound) == expected[j]
      inc cases
doAssert dijkstra(dense, point(0))[0][0] == 0
let nested = TupleSeq((2,3), 5)
doAssert nested.len == 2 and nested[1][2] == 5
doAssert cases == 372
