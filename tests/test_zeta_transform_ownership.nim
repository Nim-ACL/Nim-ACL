import atcoder/extra/math/zeta_transform
type Counted = object
  value: int
var copies = 0
proc `=copy`(a: var Counted; b: Counted) =
  inc copies
  a.value = b.value
proc `+=`(a: var Counted; b: Counted) = a.value += b.value
proc `-=`(a: var Counted; b: Counted) = a.value -= b.value
let cells = [Counted(value: 1), Counted(value: 2), Counted(value: 3), Counted(value: 4)]
var transformed = zeta_subset(cells)
doAssert transformed == @[Counted(value: 1), Counted(value: 3), Counted(value: 4), Counted(value: 10)]
doAssert movius_subset(transformed) == @cells
transformed[0].value = 900
doAssert cells[0].value == 1
var calls = 0
proc failingAdd(a: var int; b: int) =
  inc calls
  if calls == 2: raise newException(ValueError, "stop callback")
  a += b
proc failingSubtract(a: var int; b: int) =
  inc calls
  if calls == 2: raise newException(ValueError, "stop callback")
  a -= b
let original = @[1,2,3,4]
for variant in 0..<4:
  calls = 0
  var caught = false
  try:
    case variant
    of 0: discard zeta_subset(original, failingAdd)
    of 1: discard zeta_superset(original, failingAdd)
    of 2: discard movius_subset(original, failingSubtract)
    else: discard movius_superset(original, failingSubtract)
  except ValueError: caught = true
  doAssert caught and calls == 2
  doAssert original == @[1,2,3,4]
doAssert movius_subset(zeta_subset(original)) == original
echo "zeta_copy_and_exception_checks=PASS"
