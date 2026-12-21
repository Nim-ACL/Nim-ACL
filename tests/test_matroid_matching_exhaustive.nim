import atcoder/extra/graph/matroid_intersection

type Edge = (int, int)

proc matchingOracle(edges: seq[Edge]): int =
  var match = [-1, -1, -1]
  proc augment(u: int, seen: var array[3, bool]): bool =
    for (left, right) in edges:
      if left != u or seen[right]: continue
      seen[right] = true
      if match[right] == -1 or augment(match[right], seen):
        match[right] = u
        return true
  for left in 0..2:
    var seen: array[3, bool]
    if augment(left, seen): inc result

proc check() =
  for graph in 0..<512:
    var edges: seq[Edge]
    for edge in 0..<9:
      if ((graph shr edge) and 1) != 0:
        edges.add (edge div 3, edge mod 3)
    proc leftPartition(xs: openArray[bool]): bool =
      var used: array[3, bool]
      for e, selected in xs:
        if selected:
          let (u, _) = edges[e]
          if used[u]: return false
          used[u] = true
      true
    proc rightPartition(xs: openArray[bool]): bool =
      var used: array[3, bool]
      for e, selected in xs:
        if selected:
          let (_, v) = edges[e]
          if used[v]: return false
          used[v] = true
      true
    let actual = maximumCommonIndependentSet(edges.len, leftPartition, rightPartition)
    let expected = matchingOracle(edges)
    var selection = newSeq[bool](edges.len)
    var previous = -1
    for e in actual:
      doAssert e > previous and e < edges.len
      selection[e] = true
      previous = e
    doAssert leftPartition(selection) and rightPartition(selection)
    doAssert actual.len == expected

check()
echo "512 bipartite graphs matched an independent augmenting-path oracle"
