discard """
  cmd: "nim cpp -r $file"
"""

import atcoder/extra/structure/li_chao_tree

let m = high(int)
let coordinates = @[m - 2, m - 1, m]
var tree = initLiChaoTree(coordinates, m)
tree.update(1, -4)
tree.update(0, m - 6, 1 .. high(int))
for i, x in coordinates:
  let global = x - 4
  doAssert tree.query(i) == (if i == 0: global else: min(global, m - 6))

var small = initLiChaoTree(@[0, 1], m)
small.update(0, 7, 0 .. high(int))
doAssert small.query(0) == 7
doAssert small.query(1) == 7

var unsignedTree = initLiChaoTree(@[253'u8, 254'u8, 255'u8], 255'u8)
unsignedTree.update(0'u8, 13'u8)
doAssert unsignedTree.query(2) == 13'u8
