when defined(userProvidersFirst):
  import atcoder/modint
  import atcoder/extra/math/[internal_rationals, bigint, quadratic_field]
  import atcoder/extra/numeric/[primitive_identities, primitive_pi, modint_identities,
    rational_identities, bigint_identities, quadratic_identities]
else:
  import atcoder/extra/numeric/[primitive_identities, primitive_pi, modint_identities,
    rational_identities, bigint_identities, quadratic_identities]
  import atcoder/modint
  import atcoder/extra/math/[internal_rationals, bigint, quadratic_field]

type
  UserCoefficient = distinct int
  M = modint998244353
  Q = QF[M,5]
  IntegerCoeff = typeof(initbigint(0))

proc zero(_: typedesc[UserCoefficient]): UserCoefficient = UserCoefficient(11)
proc one(_: typedesc[UserCoefficient]): UserCoefficient = UserCoefficient(17)
proc pi(_: typedesc[UserCoefficient]): UserCoefficient = UserCoefficient(23)
proc identities[T](_:typedesc[T]): (T,T) =
  mixin zero, one
  (zero(T), one(T))
proc selectedCircleConstant[T](_:typedesc[T]): T =
  mixin pi
  pi(T)

doAssert identities(int) == (0,1)
doAssert identities(float64) == (0.0,1.0)
doAssert identities(M) == (M.init(0),M.init(1))
doAssert identities(Rational[int]) == (initRational(0,1),initRational(1,1))
doAssert identities(IntegerCoeff) == (initbigint(0),initbigint(1))
doAssert identities(Q) == (Q.init(0),Q.init(1))
let (z,o)=identities(UserCoefficient)
doAssert int(z)==11 and int(o)==17
doAssert int(selectedCircleConstant(UserCoefficient))==23
doAssert selectedCircleConstant(float64)>3.14
