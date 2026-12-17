import atcoder/modint
import atcoder/extra/math/[formal_power_series, ntt]

type Mint = modint998244353
for n in [0, 1, 2, 3, 4, 5, 7, 8, 9, 15, 16, 17, 63, 64, 65, 127, 128, 129]:
  var coefficients = newSeq[Mint](n)
  var original = newSeq[Mint](n)
  for i in 0..<n:
    coefficients[i] = Mint.init(i*i + 7*i - 9)
    original[i] = coefficients[i]
  let derivative = coefficients.diff()
  let antiderivative = coefficients.integral()
  doAssert derivative.len == max(0, n - 1)
  doAssert antiderivative.len == n + 1
  doAssert antiderivative[0] == Mint.init(0)
  for i in 1..<n:
    doAssert derivative[i - 1] == original[i] * Mint.init(i)
  for i in 0..<n:
    doAssert antiderivative[i + 1] * Mint.init(i + 1) == original[i]
  doAssert antiderivative.diff() == original
  doAssert coefficients == original

let zero = @[Mint.init(0)]
doAssert zero.exp(1) == @[Mint.init(1)]
echo "18 derivative and integral pairs plus the one-term exponential boundary matched"
