import std/random
import atcoder/extra/heuristic/zobrist

template rejects(body: untyped) =
  block:
    var caught = false
    try: body
    except ValueError: caught = true
    doAssert caught

var rng = initRand(821)
var oracleRng = initRand(821)
let domains = [2, 3, 2]
let table = initZobristTable(domains, rng)
var oracle: array[3, seq[uint64]]
for i, count in domains:
  for j in 0 ..< count:
    oracle[i].add oracleRng.next()
    doAssert table[i, j] == oracle[i][j]
doAssert rng.next() == oracleRng.next()
proc full(values: openArray[int]): uint64 =
  for i, value in values: result = result xor oracle[i][value]
for a in 0 ..< 2:
  for b in 0 ..< 3:
    for c in 0 ..< 2:
      let state = [a, b, c]
      let before = table.hashState(state)
      doAssert before == full(state)
      for pos, domain in domains:
        for replacement in 0 ..< domain:
          var copy = state
          copy[pos] = replacement
          var h = before
          table.updateHash(h, pos, state[pos], replacement)
          doAssert h == full(copy)
          table.updateHash(h, pos, replacement, state[pos])
          doAssert h == before

var moves = initRand(51)
var state = [0, 0, 0]
var cached = table.hashState(state)
for step in 0 ..< 10000:
  let pos = moves.rand(2)
  let old = state[pos]
  let replacement = moves.rand(domains[pos] - 1)
  table.updateHash(cached, pos, old, replacement)
  state[pos] = replacement
  doAssert cached == full(state)

var noDraw = initRand(91)
var expectedRng = noDraw
let empty = initZobristTable([], noDraw)
let defaultTable = default(ZobristTable)
doAssert empty.len == 0 and defaultTable.len == 0
doAssert empty.hashState([]) == 0 and defaultTable.hashState([]) == 0
rejects: discard initZobristTable([1, 0], noDraw)
rejects: discard initZobristTable([-1], noDraw)
rejects: discard initZobristTable([high(int), 1], noDraw)
doAssert noDraw.next() == expectedRng.next()

rejects: discard table[-1, 0]
rejects: discard table[table.len, 0]
rejects: discard table[0, -1]
rejects: discard table[1, 3]
rejects: discard defaultTable[0, 0]
rejects: discard table.hashState([0, 0])
rejects: discard table.hashState([0, 0, 0, 0])
rejects: discard table.hashState([0, 3, 0])
let preserved = cached
rejects: table.updateHash(cached, 0, 2, 1)
doAssert cached == preserved
rejects: table.updateHash(cached, 0, 1, 2)
doAssert cached == preserved
rejects: table.updateHash(cached, 0, 2, 2)
doAssert cached == preserved
echo "HEURISTIC_ZOBRIST_OK"
