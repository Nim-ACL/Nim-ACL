import atcoder/extra/other/itertools

type Position = distinct int
proc `<=`(a, b: Position): bool = int(a) <= int(b)

var values: seq[int]
for row in cartesianPower(Position(1) .. Position(2), 1):
  values.add(int(row[0]))
doAssert values == @[1, 2]
echo "DISTINCT_ORDINAL_OK"
