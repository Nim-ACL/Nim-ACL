import atcoder/modint
import atcoder/extra/math/quadratic_field

proc checkedUnitInverse[T](x: T): T =
  when T is ModInt:
    result = x.inv()
    if result * x != T.init(1):
      raise newException(ValueError, "batch inversion requires units")
  else:
    type M = T.T
    let norm = x.a * x.a - x.b * x.b * M.init(T.d)
    let reciprocal = checkedUnitInverse(norm)
    result = T.init(x.a * reciprocal, -x.b * reciprocal)

proc batchImpl[T](values: openArray[T]; identity: T): seq[T] =
  mixin `*`
  if values.len == 0: return @[]
  if values.len == 1: return @[checkedUnitInverse(values[0])]
  result = newSeq[T](values.len)
  var product = identity
  for i, value in values:
    result[i] = product
    product = product * value
  var suffix = checkedUnitInverse(product)
  for i in countdown(values.high, 1):
    result[i] = result[i] * suffix
    suffix = suffix * values[i]
  result[0] = suffix

proc batchModInt[M](values: openArray[M]): seq[M] =
  ## Values must be canonical residues under an unchanged modulus.
  ## For nonempty input the modulus must be at least two.
  if values.len == 0: return @[]
  if M.mod < 2:
    raise newException(ValueError, "batch inversion requires modulus >= 2")
  batchImpl(values, M.init(1))

proc batchInv*[M: static[int]](values: openArray[StaticModInt[M]]): seq[StaticModInt[M]] =
  batchModInt(values)

proc batchInv*[I: static[int]](values: openArray[DynamicModInt[I]]): seq[DynamicModInt[I]] =
  batchModInt(values)

proc batchInv*[M; D: static[int]](values: openArray[QF[M, D]]): seq[QF[M, D]] =
  ## A quadratic element is a unit exactly when its norm is a unit.
  when M isnot ModInt: {.error: "batchInv QF requires ModInt coefficients".}
  if values.len == 0: return @[]
  if M.mod < 2:
    raise newException(ValueError, "batch inversion requires modulus >= 2")
  batchImpl(values, QF[M, D].init(1))
