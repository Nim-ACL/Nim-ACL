import std/bitops
import atcoder/extra/math/zeta_transform

var oracleChecks = 0
proc independent(f: openArray[int]; subset, inverse: bool): seq[int] =
  result = newSeq[int](f.len)
  for s in 0 ..< f.len:
    for t in 0 ..< f.len:
      if (subset and (t and s) == t) or
          (not subset and (t and s) == s):
        if inverse and (countSetBits(t xor s) and 1) == 1:
          result[s] -= f[t]
        else:
          result[s] += f[t]

proc checkInput(f: seq[int]) =
  let snapshot = f
  let zSub = independent(f, true, false)
  let zSuper = independent(f, false, false)
  let mSub = independent(f, true, true)
  let mSuper = independent(f, false, true)
  doAssert zeta_subset(f) == zSub
  doAssert zeta_superset(f) == zSuper
  doAssert movius_subset(f) == mSub
  doAssert movius_superset(f) == mSuper
  oracleChecks += 4
  doAssert zeta_transform(f, true) == zSub
  doAssert zeta_transform(f) == zSuper
  doAssert movius_transform(f, true) == mSub
  doAssert movius_transform(f) == mSuper
  doAssert movius_subset(zSub) == f
  doAssert movius_superset(zSuper) == f
  doAssert f == snapshot
  var detached = zeta_subset(f)
  detached[0] += 100
  doAssert f == snapshot

# Exhaustive coefficients {-1,0,1}, then reproducible small signed integers.
for n in [1, 2, 4]:
  var variants = 1
  for j in 0 ..< n: variants *= 3
  for code in 0 ..< variants:
    var rest = code
    var f = newSeq[int](n)
    for j in 0 ..< n:
      f[j] = rest mod 3 - 1
      rest = rest div 3
    checkInput(f)
var rng = 0xC0FFEE123456789'u64
for bits in 0 .. 6:
  let n = 1 shl bits
  for trial in 0 ..< 32:
    var f = newSeq[int](n)
    for j in 0 ..< n:
      rng = rng * 6364136223846793005'u64 + 1442695040888963407'u64
      f[j] = int((rng shr 32) mod 65) - 32
    checkInput(f)

block:
  var calls = 0
  proc add(a: var int; b: int) =
    inc calls
    a += b
  proc subtract(a: var int; b: int) =
    inc calls
    a -= b
  let f = @[1, 3, 7, 13, 19, 23, 31, 41]
  doAssert zeta_subset(f, add) == independent(f, true, false)
  doAssert calls == 12
  calls = 0
  doAssert zeta_superset(f, add) == independent(f, false, false)
  doAssert calls == 12
  calls = 0
  doAssert movius_subset(f, subtract) == independent(f, true, true)
  doAssert calls == 12
  calls = 0
  doAssert movius_superset(f, subtract) == independent(f, false, true)
  doAssert calls == 12

# Caller-defined operators still resolve in the generic default helpers.
type Cell = object
  value: int
proc `+=`(a: var Cell; b: Cell) = a.value += b.value
proc `-=`(a: var Cell; b: Cell) = a.value -= b.value
let cells = @[Cell(value: 2), Cell(value: 5), Cell(value: -1), Cell(value: 7)]
let transformed = zeta_subset(cells)
doAssert transformed == @[Cell(value: 2), Cell(value: 7), Cell(value: 1), Cell(value: 13)]
doAssert movius_subset(transformed) == cells
proc addCell(a: var Cell; b: Cell) = a.value += b.value
proc subtractCell(a: var Cell; b: Cell) = a.value -= b.value
doAssert movius_subset(zeta_subset(cells, addCell), subtractCell) == cells
let floats = [1.0, 2.0, -3.0, 4.0]
doAssert zeta_subset(floats) == @[1.0, 3.0, -2.0, 4.0]
doAssert movius_superset(zeta_superset(floats)) == @floats
let sourceArray = [1, 2, 3, 4]
doAssert zeta_subset(sourceArray) == @[1, 3, 4, 10]
# Reference payload uses normal Nim element sharing, not a deep clone contract.
type Payload = ref object
  value: int
proc `+=`(a: var Payload; b: Payload) = a.value += b.value
let payload = Payload(value: 4)
let referenceResult = zeta_subset([payload])
referenceResult[0].value = 9
doAssert payload.value == 9

doAssert oracleChecks == 1268
echo "zeta_oracle_checks=", oracleChecks
