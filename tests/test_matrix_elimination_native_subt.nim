import std/[rationals, options]
import atcoder/extra/math/matrix
import atcoder/extra/other/operator

type Q = Rational[int]
proc q(n:int):Q = initRational[int](n,1)
const field = getOperator(Q):
  zero() = q(0)
  unit() = q(1)
  add(a,b) = a+b
  mult(a,b) = a*b
  divide(a,b) = a/b
  isZero(a) = a==q(0)
type M = DynamicMatrixType(Q,field)
let a = M.init(@[@[q(0),q(1)],@[q(2),q(3)]])
doAssert a.determinant() == q(-2)
doAssert (a.inv()*a).equals(a.unit())
let rectangular = M.init(@[@[q(1),q(2)]])
let (x,basis) = rectangular.linearEquations(@[q(3)]).get
doAssert rectangular*x == @[q(3)]
doAssert basis.len == 1 and rectangular*basis[0] == @[q(0)]
