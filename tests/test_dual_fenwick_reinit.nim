discard """
  cmd: "nim cpp -r $file"
"""

import atcoder/extra/structure/dual_fenwicktree

type Tree = DualFenwickTree.getType(int)
var tree = Tree.init(5)
tree.add(3, 7)
tree.add(1, 2)
doAssert tree[0]==9 and tree[1]==7 and tree[2]==7 and tree[3]==0
tree.init(2)
doAssert tree.len==2 and tree[0]==0 and tree[1]==0
let other = DualFenwickTreeType(int).init(1)
doAssert other[0]==0

tree.init(0)
doAssert tree.len == 0
tree.init(5)
for i in 0..<tree.len:
  doAssert tree[i] == 0
