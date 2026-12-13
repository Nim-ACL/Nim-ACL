discard """
  cmd: "nim cpp -r $file"
"""

import atcoder/extra/graph/graph_template_directed_undirected

var graph = initUndirectedGraph[int](5)
let edges = [(0, 1, 3), (0, 1, 4), (1, 1, 5), (2, 4, 6), (4, 0, 7), (0, 0, 8)]
var reference: array[5, seq[tuple[dst, weight, rev: int]]]
for (u, v, w) in edges:
  let uIdx = reference[u].len
  reference[u].add((v, w, -1))
  let vIdx = reference[v].len
  reference[v].add((u, w, uIdx))
  reference[u][uIdx].rev = vIdx
  graph.addEdge(u, v, w)
  for vertex in 0..reference.high:
    doAssert graph[vertex].len == reference[vertex].len
    for i, edge in graph[vertex]:
      doAssert (edge.dst, edge.weight, edge.rev) == reference[vertex][i]
      let reverse = graph[edge.dst][edge.rev]
      doAssert reverse.dst == vertex and reverse.rev == i and reverse.weight == edge.weight
