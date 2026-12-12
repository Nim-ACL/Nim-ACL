discard """
  cmd: "nim cpp -r $file"
"""

import atcoder/extra/other/cfor

var visited: seq[int]
cfor((var i = 0), i < 8, inc i):
  if i == 2: continue
  if i == 5: break
  visited.add(i)
doAssert visited == @[0, 1, 3, 4]

var stages: seq[int]
For((), (), ()):
  stages.add(3)
  break
doAssert stages == @[3]
