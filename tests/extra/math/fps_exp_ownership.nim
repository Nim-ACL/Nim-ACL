import atcoder/modint
import atcoder/extra/math/[formal_power_series, ntt]

type Mint = modint998244353

proc exponentialOracle(f: openArray[Mint], degree: int): seq[Mint] =
  result = newSeq[Mint](degree)
  result[0] = Mint.init(1)
  for n in 1..<degree:
    var total = Mint.init(0)
    for i in 1..min(n, f.high):
      total += Mint.init(i) * f[i] * result[n - i]
    result[n] = total / Mint.init(n)

proc check(f: seq[Mint], degree: int) =
  var before = newSeq[Mint](f.len)
  for i in 0..<f.len:
    before[i] = f[i]
  let actual = f.exp(degree)
  doAssert actual == exponentialOracle(f, degree), "degree " & $degree
  doAssert f == before

let x = @[Mint.init(0), Mint.init(1), Mint.init(0), Mint.init(0)]
check(x, 4)
for degree in [1, 2, 3, 4, 5, 7, 8, 9, 15, 16, 17, 31, 32, 33, 60, 61, 63, 64, 65, 127, 128, 129]:
  check(x, degree)
  check(@[Mint.init(0)], degree)
  var dense = newSeq[Mint](degree)
  for i in 1..<degree: dense[i] = Mint.init(i * i - 7 * i + 19)
  check(dense, degree)
echo "67 independent coefficient recurrence and ownership checks passed"
