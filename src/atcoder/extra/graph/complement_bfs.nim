when not declared ATCODER_EXTRA_GRAPH_COMPLEMENT_BFS_HPP:
  const ATCODER_EXTRA_GRAPH_COMPLEMENT_BFS_HPP* = 1

  proc complementBfsDistances*(
    graph: openArray[seq[int]], source: int
  ): seq[int] =
    ## Returns BFS distances in the complement of the given outgoing edges.
    ## Vertex IDs must be in 0 ..< graph.len. Unreachable distances are -1.
    ## Self loops and duplicate edges are allowed. Time is O(V + E).
    let n = graph.len
    doAssert source in 0..<n
    result = newSeq[int](n)
    var remaining = newSeqOfCap[int](n - 1)
    for v in 0..<n:
      if v != source:
        result[v] = -1
        remaining.add(v)
    var queue = @[source]
    var head = 0
    var marked = newSeq[int](n)
    while head < queue.len and remaining.len > 0:
      let u = queue[head]
      inc head
      let stamp = u + 1
      for v in graph[u]:
        marked[v] = stamp
      var kept = 0
      for i in 0..<remaining.len:
        let v = remaining[i]
        if marked[v] == stamp:
          remaining[kept] = v
          inc kept
        else:
          result[v] = result[u] + 1
          queue.add(v)
      remaining.setLen(kept)
