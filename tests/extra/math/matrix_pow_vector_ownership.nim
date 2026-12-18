import atcoder/modint
import atcoder/extra/math/[matrix, ntt]
import atcoder/extra/other/operator

type
  Mint = modint998244353
  Truncated = seq[Mint]

proc coeffs(a: openArray[int]): Truncated =
  for x in a: result.add Mint.init(x)

const op = getOperator(Truncated):
  zero() = coeffs([0,0,0])
  unit() = coeffs([1,0,0])
  add(a,b) = coeffs([a[0].val+b[0].val,a[1].val+b[1].val,a[2].val+b[2].val])
  subt(a,b) = coeffs([a[0].val-b[0].val,a[1].val-b[1].val,a[2].val-b[2].val])
  mult(a,b) = ntt.multiply(a,b)[0..<3]

type Mat = DynamicMatrixType(Truncated, op)
var a = Mat.init(2,2)
var b = Mat.init(2,2)
a[0,1] = coeffs([0,1,0])
b[1,0] = coeffs([0,1,0])
let ab = a*b
let ba = b*a
doAssert ab[0,0] == coeffs([0,0,1]) and ab[1,1] == coeffs([0,0,0])
doAssert ba[1,1] == coeffs([0,0,1]) and ba[0,0] == coeffs([0,0,0])
let unit = Mat.unit(2)
doAssert (a * unit)[0,1] == a[0,1]
doAssert ((a + b) - b)[0,1] == a[0,1]
var c = Mat.unit(2)
c[0,1] = coeffs([0,1,0])
let v = @[coeffs([0,0,0]),coeffs([1,0,0])]
let powered = c.pow(3, v)
echo "A^3 * v ", powered
doAssert powered == @[coeffs([0,3,0]),coeffs([1,0,0])]
echo "matrix add, subtract, product, identity, order and power action passed"

type IntMat = DynamicMatrixType(int)
var d = IntMat.unit(2)
d[0,1] = 1
doAssert d.pow(0, @[0,1]) == @[0,1]
doAssert d.pow(1, @[0,1]) == @[1,1]
doAssert d.pow(3, @[0,1]) == @[3,1]
echo "scalar-vector action passed"
