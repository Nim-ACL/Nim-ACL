# Count length-n binary words with no consecutive ones, by number of ones <= 12.
# The vector holds the word counts ending in 0 and 1. The x transition adds a 1.
import atcoder/modint
import atcoder/extra/math/[matrix, ntt]
import atcoder/extra/other/operator

const limit = 12
type Mint = modint998244353
type Polynomial = seq[Mint]

proc monomial(degree: int): Polynomial =
  result = newSeq[Mint](limit+1)
  result[degree] = Mint.init(1)

proc addCoefficients(a, b: Polynomial): Polynomial =
  result = newSeq[Mint](limit+1)
  for i in 0..limit: result[i] = a[i] + b[i]

proc subtractCoefficients(a, b: Polynomial): Polynomial =
  result = newSeq[Mint](limit+1)
  for i in 0..limit: result[i] = a[i] - b[i]

proc multiplyTruncated(a, b: Polynomial): Polynomial =
  result = ntt.multiply(a,b)
  result.setLen(limit+1)

const operations = getOperator(Polynomial):
  zero() = newSeq[Mint](limit+1)
  unit() = monomial(0)
  add(a,b) = addCoefficients(a,b)
  subt(a,b) = subtractCoefficients(a,b)
  mult(a,b) = multiplyTruncated(a,b)

type Transition = DynamicMatrixType(Polynomial, operations)

proc byDynamicProgramming(length: int): Polynomial =
  var endingZero = monomial(0)
  var endingOne = newSeq[Mint](limit+1)
  for _ in 0..<length:
    var newZero = newSeq[Mint](limit+1)
    var newOne = newSeq[Mint](limit+1)
    for count in 0..limit:
      newZero[count] = endingZero[count] + endingOne[count]
      if count > 0: newOne[count] = endingZero[count-1]
    endingZero = move(newZero)
    endingOne = move(newOne)
  addCoefficients(endingZero, endingOne)

var step = Transition.init(2,2)
step[0,0] = monomial(0)
step[0,1] = monomial(0)
step[1,0] = monomial(1)
let initial = @[monomial(0), newSeq[Mint](limit+1)]
for length in [0,1,2,3,4,7,25,129]:
  let answer = step.pow(length, initial)
  let counts = addCoefficients(answer[0], answer[1])
  doAssert counts == byDynamicProgramming(length)
  doAssert answer[0].len == limit+1 and answer[1].len == limit+1
  doAssert initial == @[monomial(0), newSeq[Mint](limit+1)]
  doAssert step[0,0] == monomial(0) and step[0,1] == monomial(0)
  doAssert step[1,0] == monomial(1) and step[1,1] == newSeq[Mint](limit+1)
# A second oracle enumerates all binary words of length four.
var exhaustive = newSeq[Mint](limit+1)
for mask in 0..<16:
  if (mask and (mask shl 1)) == 0:
    var ones = 0
    for i in 0..<4: ones += (mask shr i) and 1
    exhaustive[ones] += Mint.init(1)
let lengthFour = step.pow(4, initial)
doAssert addCoefficients(lengthFour[0],lengthFour[1]) == exhaustive
doAssert exhaustive[0..2] == @[Mint.init(1),Mint.init(4),Mint.init(3)]
echo "Eight linear-DP comparisons and all 16 length-four words passed"
