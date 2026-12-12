discard """
  cmd: "nim cpp -r $file"
"""
import atcoder/extra/structure/splay_tree

var t = initSplayTree[int]()
let first = t.initNode()
let next = t.initNode(7)
doAssert first.key == 0 and next.key == 7 and first.id != next.id
t.push_front_node(t.root, next)
t.push_front_node(t.root, first)
doAssert t.toSeq() == @[0, 7]
