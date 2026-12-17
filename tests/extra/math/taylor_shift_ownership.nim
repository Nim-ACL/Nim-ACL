import atcoder/modint
import atcoder/extra/math/polynomial_taylor_shift

type Mint = modint998244353

proc oracle(f: seq[Mint], c: Mint): seq[Mint] =
  # Horner substitution by the linear polynomial (X + c).
  for i in countdown(f.high, 0):
    var next = newSeq[Mint](result.len + 1)
    for j, coefficient in result:
      next[j] += coefficient * c
      next[j + 1] += coefficient
    next[0] += f[i]
    result = move(next)

for n in [0, 1, 2, 7, 59, 60, 61, 64, 65, 129]:
  var f = newSeq[Mint](n)
  var snapshot = newSeq[Mint](n)
  for i in 0..<n:
    f[i] = Mint.init(i*i*41 + 3*i + 7)
    snapshot[i] = f[i]
  for offset in [0, 2, -1]:
    let c = Mint.init(offset)
    let actual = f.taylorShift(c)
    let expected = oracle(snapshot, c)
    doAssert actual == expected,
      "Taylor n=" & $n & " c=" & $offset &
      " expected[0]=" & (if n == 0: "empty" else: $expected[0].val) &
      " got[0]=" & (if actual.len == 0: "empty" else: $actual[0].val)
    doAssert f == snapshot and actual.len == n

echo "Taylor 30 oracle cases and input preservation passed"
