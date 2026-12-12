discard """
  cmd: "nim cpp -r $file"
"""

import atcoder/extra/structure/partially_persistent_dsu

const times = [low(int), -3, 0, 1, 5, high(int) - 1, high(int)]
const edges = [(low(int), 0, 1), (-3, 2, 3), (0, 1, 2), (5, 1, 3),
               (high(int), 3, 4), (high(int), 5, 4)]
const n = 6
var ds = initPartiallyPersistentDSU(n)
doAssert ds.leader(high(int), 0) == 0
for (time, a, b) in edges:
  discard ds.merge(time, a, b)

# Build the graph afresh at each time. Reachability is independent of
# union decisions, parent pointers, and the component-size history.
for time in times:
  for start in 0..<n:
    var reached: array[n, bool]
    reached[start] = true
    var queue = @[start]
    var cursor = 0
    while cursor < queue.len:
      let vertex = queue[cursor]
      inc cursor
      for (beginTime, left, right) in edges:
        if beginTime <= time:
          let neighbor = if left == vertex: right elif right == vertex: left else: -1
          if neighbor >= 0 and not reached[neighbor]:
            reached[neighbor] = true
            queue.add(neighbor)
    doAssert reached[ds.leader(time, start)]
    doAssert ds.size(time, start) == queue.len
    for other in 0..<n:
      doAssert ds.same(time, start, other) == reached[other]
