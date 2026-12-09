import atcoder/extra/other/itertools

# Inclusive ordinal endpoints do not increment past their type's high value.
block:
  var rows: seq[seq[int]]
  for row in (int.high - 1 .. int.high) ^ 1: rows.add(row)
  doAssert rows == @[@[int.high - 1], @[int.high]]
  var bytes: seq[seq[uint8]]
  for row in cartesianPower(254'u8 .. 255'u8, 1): bytes.add(row)
  doAssert bytes == @[@[254'u8], @[255'u8]]
  var flags: seq[seq[bool]]
  for row in cartesianPower(false .. true, 2): flags.add(row)
  doAssert flags == @[@[false, false], @[false, true], @[true, false], @[true, true]]
  type Colour = enum red, green, blue
  var colours: seq[seq[Colour]]
  for row in cartesianPower(green .. blue, 1): colours.add(row)
  doAssert colours == @[@[green], @[blue]]
  for row in (int.low .. int.low + 1) ^ 1:
    doAssert row[0] == int.low or row[0] == int.low + 1
  var emptyCount = 0
  for row in (1 .. 0) ^ 2:
    discard row
    emptyCount.inc
  doAssert emptyCount == 0

template checkEndpoint(T: typedesc) =
  block:
    var rows: seq[seq[T]]
    for row in cartesianPower(T.high - T(1) .. T.high, 1): rows.add(row)
    doAssert rows == @[@[T.high - T(1)], @[T.high]]
checkEndpoint(int8)
checkEndpoint(int16)
checkEndpoint(int32)
checkEndpoint(int64)
checkEndpoint(uint8)
checkEndpoint(uint16)
checkEndpoint(uint32)
checkEndpoint(uint64)
echo "ITERTOOLS_ORDINAL_BOUNDARY_OK"
