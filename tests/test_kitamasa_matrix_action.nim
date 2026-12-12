discard """
  cmd: "nim cpp -r $file"
"""

import atcoder/modint
import atcoder/extra/math/[ntt, formal_power_series, matrix, kitamasa]

type Mint = modint998244353
type Mat = DynamicMatrixType(Mint)
let fibonacci = Mat.init([[1, 1], [1, 0]])
let basis = Mat.initVector([1, 0])
doAssert fibonacci.kitamasa(basis, 2) == Mat.initVector([2, 1])
doAssert fibonacci.kitamasa(basis, 10) == Mat.initVector([89, 55])

const modulus = 998244353'i64
for n in 2..5:
  for seed in 0..5:
    var raw = newSeq[seq[int]](n)
    var a = Mat.init(n)
    var b = Mat.initVector(n)
    var expected = newSeq[int64](n)
    for i in 0..<n:
      raw[i] = newSeq[int](n)
      expected[i] = int64((seed + 3 * i) mod 7)
      b[i] = Mint.init(expected[i])
      for j in 0..<n:
        raw[i][j] = ((i * 3 + j * 5 + seed) mod 7) - 3
        a[i, j] = Mint.init(raw[i][j])
    for power in 0..11:
      let result = a.kitamasa(b, power)
      for i, wanted in expected:
        doAssert result[i].val == wanted
      var next = newSeq[int64](n)
      for i in 0..<n:
        var total = 0'i64
        for j in 0..<n:
          total += raw[i][j].int64 * expected[j]
        next[i] = (total mod modulus + modulus) mod modulus
      expected = next
    for i in 0..<n:
      doAssert b[i].val == (seed + 3 * i) mod 7
      for j in 0..<n:
        doAssert a[i, j] == Mint(raw[i][j])
