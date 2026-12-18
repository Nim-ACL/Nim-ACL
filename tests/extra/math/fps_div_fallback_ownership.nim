import atcoder/modint
import atcoder/extra/math/formal_power_series
type Mint = modint998244353

static: doAssert not Mint.hasFFT()
for n in [1, 4, 5, 31, 64]:
  var given = newSeq[Mint](n)
  var wanted = newSeq[Mint](n)
  for i in 0..<n:
    given[i] = Mint.init(3 - i*i)
  let divisor = @[Mint.init(2), Mint.init(-1), Mint.init(3)]
  for i in 0..<n:
    var value = given[i]
    for j in 1..min(i, divisor.high):
      value -= divisor[j] * wanted[i - j]
    wanted[i] = value / divisor[0]
  let outOfPlace = given.divNaive(divisor)
  doAssert outOfPlace == wanted
  given /= divisor
  if given != wanted:
    echo "length ", n, " actual ", given, " expected ", wanted
  doAssert given == wanted, "naive div= length " & $n
echo "5 no-NTT division ownership comparisons passed"

var same = @[Mint.init(3), Mint.init(-1), Mint.init(2)]
same /= same
doAssert same == @[Mint.init(1), Mint.init(0), Mint.init(0)]
