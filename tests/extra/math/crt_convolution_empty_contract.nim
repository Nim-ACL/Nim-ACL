import atcoder/modint
import atcoder/extra/math/[ntt, formal_power_series]

type M = modint1000000007
let empty: FormalPowerSeries[M] = @[]
let nonempty: FormalPowerSeries[M] = @[M.init(1),M.init(3),M.init(7)]
doAssert (empty * nonempty).len == 0 and (nonempty * empty).len == 0
var failures = 0
for label, pair in [(empty,empty),(empty,nonempty),(nonempty,empty)]:
  try:
    let output = ntt.multiply(pair[0],pair[1])
    if output.len != 0:
      echo label, " got length ", output.len
      inc failures
  except Defect as e:
    echo label, " got ", e.name
    inc failures
doAssert failures == 0

for (n,m) in [(1,1),(1,65),(60,61),(61,61),(65,129)]:
  var a = newSeq[M](n)
  var b = newSeq[M](m)
  var checked = newSeq[M](n+m-1)
  for i in 0..<n: a[i] = M.init(i*i+7)
  for j in 0..<m: b[j] = M.init(-3*j+11)
  for i in 0..<n:
    for j in 0..<m:
      checked[i+j] += a[i]*b[j]
  doAssert ntt.multiply(a,b) == checked
  for i in 0..<n: doAssert a[i] == M.init(i*i+7)
  for j in 0..<m: doAssert b[j] == M.init(-3*j+11)
echo "CRT empty, boundary and input ownership passed"
