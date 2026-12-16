when defined(reverseImport):
  import atcoder/extra/numeric/[primitive_identities, modint_identities, quadratic_identities, rational_identities]
  import atcoder/extra/math/polynomial
else:
  import atcoder/extra/math/polynomial
  import atcoder/extra/numeric/[primitive_identities, modint_identities, quadratic_identities, rational_identities]
import atcoder/modint
import atcoder/extra/math/[quadratic_field, internal_rationals]
import std/math
when not defined(coreOnly):
  import atcoder/extra/math/bigint
  import atcoder/extra/numeric/bigint_identities

type
  M = modint998244353
  C = StaticModInt[15]
  D = DynamicModInt[124]
  Q = M{5}
  R = Rational[int]
  Custom = object
    value: int
  Compound = object
    value: int

proc `+`(a,b: Custom): Custom = Custom(value:a.value+b.value)
proc `*`(a,b: Custom): Custom = Custom(value:a.value*b.value)
proc `+=`(a: var Compound,b: Compound) = a.value += b.value
proc `*=`(a: var Compound,b: Compound) = a.value *= b.value

proc calc[T](f: seq[T], x: T): T = polynomial.eval(f,x)
D.setMod(15)
doAssert calc(@[2,3,4], 2) == 24
doAssert calc(newSeq[int](), 2) == 0
doAssert calc(@[2'f32,3'f32,4'f32], 2'f32) == 24'f32
doAssert calc(@[2.0,3.0,4.0], 2.0) == 24.0
doAssert classify(calc(@[2.0], Inf)) == fcNan
doAssert calc(newSeq[float32](), 2'f32) == 0'f32
doAssert calc(@[M.init(2), M.init(3), M.init(4)], M.init(2)) == M.init(24)
doAssert calc(@[D.init(2), D.init(3), D.init(4)], D.init(2)) == D.init(9)
doAssert calc(@[C.init(2), C.init(3), C.init(4)], C.init(2)) == C.init(9)
doAssert calc(newSeq[M](), M.init(2)) == M.init(0)
doAssert calc(newSeq[D](), D.init(2)) == D.init(0)
doAssert calc(newSeq[C](), C.init(2)) == C.init(0)
let point = Q.init(2,1)
doAssert calc(@[Q.init(2), Q.init(3)], point) == Q.init(8,3)
doAssert calc(newSeq[Q](), point) == Q.init(0)
doAssert calc(@[initRational(2,3), initRational(3,5)], initRational(2,3)) == initRational(16,15)
doAssert calc(newSeq[R](), initRational(1,2)) == initRational(0,1)
when not defined(coreOnly):
  let big = initBigInt(2)
  doAssert calc(@[initBigInt(2), initBigInt(3), initBigInt(4)], big) == initBigInt(24)
  doAssert calc(newSeq[typeof(big)](), big) == initBigInt(0)
let u = Custom(value:2)
doAssert calc(@[u,Custom(value:3)],u).value == 8
doAssert calc(@[Compound(value:2),Compound(value:3)],Compound(value:2)).value == 8
var rejected = false
try:
  discard calc(newSeq[Custom](),u)
except ValueError:
  rejected = true
doAssert rejected
echo "polynomial eval contract passed"

type Legacy = distinct int
proc zero(t: typedesc[Legacy]): Legacy = Legacy(13)
proc `*=`(a: var Legacy, b: Legacy) = a = Legacy(int(a) * int(b))
proc `+=`(a: var Legacy, b: Legacy) = a = Legacy(int(a) + int(b))
doAssert int(calc(newSeq[Legacy](), Legacy(2))) == 0
doAssert int(calc(@[Legacy(2), Legacy(3)], Legacy(2))) == 8

proc checkLegacyFloat[T: SomeFloat]() =
  doAssert classify(calc(@[T(3)], T(Inf))) == fcNan
  doAssert classify(calc(@[T(3)], T(NegInf))) == fcNan
  doAssert classify(calc(@[T(3)], T(NaN))) == fcNan
  doAssert classify(calc(@[T(-0.0)], T(1))) == fcZero
  doAssert classify(calc(newSeq[T](), T(-0.0))) == fcZero
  doAssert calc(@[T(2), T(3), T(4)], T(2)) == T(24)

checkLegacyFloat[float32]()
checkLegacyFloat[float64]()
