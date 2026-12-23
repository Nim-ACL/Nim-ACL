import std/options
import atcoder/extra/math/matrix
import atcoder/extra/other/operator

# A field element x in F5 is represented by 2*x mod 5.
type Encoded = distinct int
func add(a,b: Encoded): Encoded = Encoded((int(a)+int(b)) mod 5)
func sub(a,b: Encoded): Encoded = Encoded((int(a)+5-int(b)) mod 5)
func mul(a,b: Encoded): Encoded = Encoded((3*int(a)*int(b)) mod 5)
func divide(a,b: Encoded): Encoded =
  for i in 0..4:
    if int(mul(b,Encoded(i))) == int(a): return Encoded(i)
  raise newException(ValueError, "zero divisor")
proc `*=`(a: var Encoded,b: Encoded) = a = mul(a,b)
proc `-=`(a: var Encoded,b: Encoded) = a = sub(a,b)
func `*`(a,b: Encoded): Encoded = mul(a,b)

const field = getOperator(Encoded):
  zero() = Encoded(0)
  unit() = Encoded(2)
  add(a,b) = add(a,b)
  subt(a,b) = sub(a,b)
  mult(a,b) = mul(a,b)
  divide(a,b) = divide(a,b)
  isZero(a) = int(a) == 0
type M = DynamicMatrixType(Encoded,field)
let a = M.init([@[Encoded(2), Encoded(2)]])
let (particular,basis) = a.linearEquations(M.initVector(1)).get
doAssert basis.len == 1
doAssert int((a*basis[0])[0]) == 0, "emitted basis vector must belong to the kernel"
doAssert int(basis[0][1]) == 2
let square = M.init(@[@[Encoded(0),Encoded(2)],@[Encoded(2),Encoded(2)]])
doAssert int(square.determinant) == 3
let identity = square*square.inv
for i in 0..<2:
  for j in 0..<2:
    doAssert int(identity[i,j]) == (if i==j: 2 else: 0)
