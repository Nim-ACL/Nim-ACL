import atcoder/extra/other/itertools
var rows: seq[seq[int]]
for row in (int.high .. int.high) ^ 1:
  rows.add(row)
doAssert rows == @[@[int.high]]
echo "ORDINAL_MINIMAL_OK"
