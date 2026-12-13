discard """
  cmd: "nim cpp -r $file"
"""
import atcoder/extra/structure/trie

var tree = initTrie[26, ord('a')]()
tree.add("", 7)
tree.add("a", 10)
tree.add("ab", 11)
tree.add("ab", 12)
var observed: seq[int]
tree.query("abc", proc(id: int) = observed.add(id))
doAssert observed == @[7, 10, 11, 12]
observed.setLen(0)
tree.query("z", proc(id: int) = observed.add(id))
doAssert observed == @[7]
