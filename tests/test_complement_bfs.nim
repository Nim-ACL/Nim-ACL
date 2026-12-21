import atcoder/extra/graph/complement_bfs

proc check(n: int; directed: bool): int =
  var pairs: seq[(int, int)]
  for u in 0..<n:
    for v in 0..<n:
      if (directed and u != v) or (not directed and u < v):
        pairs.add (u, v)
  for mask in 0..<(1 shl pairs.len):
    var dense = newSeq[seq[bool]](n)
    for row in dense.mitems: row = newSeq[bool](n)
    var adjacency = newSeq[seq[int]](n)
    for i, (u, v) in pairs:
      if ((mask shr i) and 1) == 0: continue
      dense[u][v] = true
      adjacency[u].add(v)
      if not directed:
        dense[v][u] = true
        adjacency[v].add(u)
      if i mod 7 == 0: adjacency[u].add(v)
    for source in 0..<n:
      adjacency[source].add(source)
      var expected = newSeq[int](n)
      for d in expected.mitems: d = -1
      expected[source] = 0
      for depth in 0..<n:
        for u in 0..<n:
          if expected[u] != depth: continue
          for v in 0..<n:
            if not dense[u][v] and expected[v] < 0: expected[v] = depth + 1
      doAssert complementBfsDistances(adjacency, source) == expected
    inc result

var count = 0
for n in 1..6: count += check(n, false)
for n in 1..4: count += check(n, true)
echo count, " exhaustive complement graphs"
