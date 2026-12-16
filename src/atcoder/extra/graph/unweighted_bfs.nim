when not declared ATCODER_UNWEIGHTED_BFS_HPP:
  const ATCODER_UNWEIGHTED_BFS_HPP* = 1

  import std/deques
  import atcoder/extra/graph/[graph_template, static_graph]

  type
    GraphLike* = concept graph
      vertexCount(graph) is int
    UnweightedGraphLike* = concept graph
      graph is GraphLike
      for vertex in neighbors(graph, 0):
        vertex is int

  proc vertexCount*[G: Graph](graph: G): int = graph.len

  iterator neighbors*[G: Graph](graph: G; vertex: int): int =
    for edge in graph[vertex]:
      yield edge.dst

  proc vertexCount*(graph: seq[seq[int]]): int = graph.len

  iterator neighbors*(graph: seq[seq[int]]; vertex: int): int =
    for destination in graph[vertex]:
      yield destination

  proc vertexCount*[T](graph: StaticGraph[T]): int = graph.len

  iterator neighbors*[T](graph: StaticGraph[T]; vertex: int): int =
    for edge in graph[vertex]:
      yield edge.dst

  proc bfsDistances*[G: UnweightedGraphLike](graph: G; source: int): seq[int] =
    ## Distance in number of edges. Requires vertex IDs in 0 ..< vertexCount.
    ## Unreachable vertices have distance -1. No graph mutation.
    mixin vertexCount, neighbors
    let count = vertexCount(graph)
    doAssert source in 0..<count
    result = newSeq[int](count)
    for d in result.mitems:
      d = -1
    var queue = initDeque[int]()
    result[source] = 0
    queue.addLast(source)
    while queue.len > 0:
      let u = queue.popFirst()
      for v in neighbors(graph, u):
        if result[v] == -1:
          result[v] = result[u] + 1
          queue.addLast(v)
