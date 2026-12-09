import std/random
import atcoder/extra/other/random_tree

proc isTree(n: int; edges: seq[(int, int)]): bool =
  if edges.len != n - 1: return false
  var reached = newSeq[bool](n)
  reached[0] = true
  for (a, b) in edges:
    if a notin 0..<n or b notin 0..<n or a == b: return false
  for step in 0..<n:
    for (a, b) in edges:
      if reached[a] or reached[b]:
        reached[a] = true
        reached[b] = true
  for seen in reached:
    if not seen: return false
  true

doAssert ATCODER_RANDOM_TREE_HPP == 1
randomize(4608)
for n in [2, 3, 5, 8, 16]:
  for trial in 0..<16:
    doAssert isTree(n, random_tree(n))
  var count = 0
  for tree in enumerate_tree(n):
    doAssert isTree(n, tree)
    inc count
    break
  doAssert count == 1
doAssert pruefer_decode(@[]) == @[(0, 1)]
echo "PRUEFER_PUBLIC_API_OK"
