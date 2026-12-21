import atcoder/extra/graph/functional_graph

proc orbitOracle(next: array[3, int], start: int, steps: uint64): int =
  var firstSeen = [-1, -1, -1]
  var visited: seq[int]
  var vertex = start
  while firstSeen[vertex] < 0:
    firstSeen[vertex] = visited.len
    visited.add vertex
    vertex = next[vertex]
  if steps < uint64(visited.len):
    return visited[int(steps)]
  let tail = firstSeen[vertex]
  let period = visited.len - tail
  visited[tail + int((steps - uint64(tail)) mod uint64(period))]

for a in 0..2:
  for b in 0..2:
    for c in 0..2:
      let next = [a, b, c]
      for maxLog in [0, 1, 31, 62, 63, 64, 65, 80]:
        let fg = initFunctionalGraph(next, maxLog)
        doAssert fg.doubling.table.len == maxLog + 1
        for vertex in 0..2:
          for steps in [0'u64, 1, 2, 3, 1'u64 shl 31, 1'u64 shl 62,
                        1'u64 shl 63, high(uint64)]:
            if maxLog < 63 and (steps shr (maxLog + 1)) != 0: continue
            let expected = orbitOracle(next, vertex, steps)
            doAssert fg[(vertex, steps)] == expected
            doAssert fg.doubling.jump(vertex, steps) == expected
            if steps <= uint64(high(int64)):
              doAssert fg.jump(vertex, int64(steps)) == expected
echo "all 27 functional digraphs on three vertices"
