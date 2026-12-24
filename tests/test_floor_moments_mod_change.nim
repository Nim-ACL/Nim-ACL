import std/[math, random]
import atcoder/modint
import atcoder/extra/math/floor_sum_general

type Mint = modint

proc check(p, l, r, slope, intercept, denominator: int) =
  Mint.setMod(p)
  let actual = floor_sum_of_linear_polynomial[Mint, 3, 3, int](
    l..r, slope, intercept, denominator)
  var expected: array[4, array[4, Mint]]
  for x in l..r:
    let y = floorDiv(slope * x + intercept, denominator)
    var px = Mint.init(1)
    for i in 0..3:
      var py = Mint.init(1)
      for j in 0..3:
        expected[i][j] += px * py
        py *= Mint.init(y)
      px *= Mint.init(x)
  for i in 0..3:
    for j in 0..3:
      doAssert actual[i][j] == expected[i][j],
        $p & " " & $i & " " & $j & " got " & $actual[i][j] &
        " expected " & $expected[i][j]

check(2, 0, 7, 3, 1, 5)
check(11, 0, 7, 3, 1, 5)
check(1, 0, 7, 3, 1, 5)
check(11, 0, 7, 3, 1, 5)
var rng = initRand(20261224)
for _ in 0..<400:
  let l = rng.rand(-8..8)
  check(rng.rand(1..50), l, l + rng.rand(-1..12),
    rng.rand(-6..6), rng.rand(-8..8), rng.rand(1..9))
# The smallest failing length in the bounded search was two.
Mint.setMod(2)
discard floor_sum_of_linear_polynomial[Mint, 0, 2, int](0..2, 1, 0, 1)
Mint.setMod(11)
doAssert floor_sum_of_linear_polynomial[Mint, 0, 2, int](
  0..1, 1, 1, 1)[0][2] == Mint.init(5)

type StaticMint = modint998244353
doAssert floor_sum_of_linear_polynomial[StaticMint, 0, 2, int](
  0..1, 1, 1, 1)[0][2] == StaticMint.init(5)
echo "404 dynamic modulus moment cases and two-point regression"
