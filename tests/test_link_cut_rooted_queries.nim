import std/random
import atcoder/extra/structure/link_cut_tree

proc auditLinkConcat(a,b:string):string = a & b
proc auditLinkReverse(a:string):string =
  for i in countdown(a.high,0): result.add(a[i])

proc verify() =
  const n = 18
  var lct = initLinkCutTree(auditLinkConcat, auditLinkReverse, "")
  type Node = typeof(lct.splay_tree.leaf)
  var nodes: array[n, Node]
  var parent: array[n,int]
  for v in 0..<n:
    nodes[v] = lct.alloc($char(ord('A')+v))
    parent[v] = -1

  proc chain(start: int): seq[int] =
    var u = start
    while u >= 0:
      result.add(u)
      u = parent[u]

  var rng = initRand(99353)
  for _ in 0..<6000:
    let u = rng.rand(0..<n)
    let v = rng.rand(0..<n)
    case rng.rand(0..3)
    of 0:
      if parent[u] < 0 and chain(v)[^1] != u:
        lct.link(nodes[u],nodes[v])
        parent[u] = v
    of 1:
      if parent[u] >= 0:
        lct.cut(nodes[u])
        parent[u] = -1
    of 2:
      lct.evert(nodes[u])
      var current = u
      var previous = -1
      while current >= 0:
        let next = parent[current]
        parent[current] = previous
        previous = current
        current = next
    else:
      discard

    let uPath = chain(u)
    let vPath = chain(v)
    doAssert lct.get_root(nodes[u]) == nodes[uPath[^1]]
    for k in -1..uPath.len:
      let expected = if k < 0 or k >= uPath.len: nil else: nodes[uPath[k]]
      doAssert lct.get_kth(nodes[u],k) == expected
    var intersection = -1
    for ancestor in uPath:
      if ancestor in vPath:
        intersection = ancestor
        break
    let common = if intersection == -1: nil else: nodes[intersection]
    doAssert lct.lca(nodes[u],nodes[v]) == common
    lct.expose(nodes[u])
    var ordered = ""
    for i in countdown(uPath.high,0):
      ordered.add(char(ord('A')+uPath[i]))
    doAssert nodes[u].sum == ordered
  echo "6000 dynamic forest steps with independent root, ancestor, LCA and noncommutative path oracle"

verify()
