import std/[algorithm, sets, strutils]
import atcoder/extra/other/random_tree

proc canonical(edges: seq[(int, int)]): string =
  var normalized: seq[(int, int)]
  for edge in edges: normalized.add((min(edge[0], edge[1]), max(edge[0], edge[1])))
  normalized.sort()
  for edge in normalized: result.add($edge[0] & ":" & $edge[1] & ";")

proc decodeOracle(code: seq[int]): seq[(int, int)] =
  let n = code.len + 2
  var degree = newSeq[int](n)
  for v in 0 ..< n: degree[v] = 1
  for v in code: inc degree[v]
  for v in code:
    var leaf = 0
    while degree[leaf] != 1: inc leaf
    result.add((leaf, v))
    dec degree[leaf]
    dec degree[v]
  var final: seq[int]
  for v in 0 ..< n:
    if degree[v] == 1: final.add(v)
  doAssert final.len == 2
  result.add((final[0], final[1]))

proc spanningTreeOracle(n: int): HashSet[string] =
  # Independent small complete-graph subset enumeration, no Prüfer code.
  var edges: seq[(int, int)]
  for a in 0 ..< n:
    for b in a+1 ..< n: edges.add((a, b))
  result = initHashSet[string]()
  for mask in 0 ..< (1 shl edges.len):
    var chosen: seq[(int, int)]
    for i, edge in edges:
      if (mask and (1 shl i)) != 0: chosen.add(edge)
    if chosen.len != n - 1: continue
    var reached = newSeq[bool](n)
    reached[0] = true
    for iteration in 0 ..< n:
      for edge in chosen:
        if reached[edge[0]] or reached[edge[1]]:
          reached[edge[0]] = true
          reached[edge[1]] = true
    var connected = true
    for value in reached: connected = connected and value
    if connected: result.incl(canonical(chosen))

var total = 0
for n in 2 .. 5:
  var expectedCount = 1
  for digit in 0 ..< n-2: expectedCount *= n
  var seen = initHashSet[string]()
  var stored: seq[seq[(int, int)]]
  var index = 0
  for tree in enumerate_tree(n):
    doAssert index < expectedCount # Safe bound even if termination regresses.
    var code = newSeq[int](n-2)
    var value = index
    for i in 0 ..< code.len:
      code[i] = value mod n
      value = value div n
    let key = canonical(tree)
    doAssert key == canonical(decodeOracle(code))
    doAssert canonical(pruefer_decode(code)) == key
    doAssert key notin seen
    seen.incl(key)
    stored.add(tree)
    inc index
  doAssert index == expectedCount
  doAssert seen == spanningTreeOracle(n)
  for tree in stored: doAssert canonical(tree) in seen
  var early = 0
  for tree in enumerate_tree(n):
    inc early
    break
  doAssert early == 1
  total += index
doAssert total == 145
doAssert random_tree(2) == @[(0, 1)]
echo "PRUEFER_ORACLE_OK ", total
