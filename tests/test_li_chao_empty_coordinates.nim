discard """
  cmd: "nim cpp -r $file"
"""

import atcoder/extra/structure/li_chao_tree

var empty = initLiChaoTree(newSeq[int](), int.high)
doAssert empty.len == 0 and empty.xs.len == 0 and empty.seg.len == 0
empty.update(1, 2)
empty.update(1, 2, low(int)..high(int))
doAssert empty.len == 0 and empty.seg.len == 0
when compileOption("assertions"):
  var invalidIndex = false
  try:
    discard empty.query(0)
  except AssertionDefect:
    invalidIndex = true
  doAssert invalidIndex

var single = initLiChaoTree(@[3, 3], int.high)
single.update(2, 1)
single.update(0, -1, 0..<0)
doAssert single.query(0) == 7
