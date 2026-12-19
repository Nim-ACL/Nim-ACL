## Opt-in coefficient and small polynomial literals for integer or Modint FPS.
import atcoder/modint

type
  LiteralCoefficient = SomeSignedInt | StaticModInt
  PolynomialExpression*[T: LiteralCoefficient] = object
    coefficients: seq[T]

const literalMaxCoefficients = 257

proc coefficient[T: LiteralCoefficient](kind: typedesc[T], x: int): T =
  when T is ModInt: T.init(x)
  else: T(x)

proc constant[T: LiteralCoefficient](x: T): PolynomialExpression[T] =
  PolynomialExpression[T](coefficients: @[x])

proc polynomialX*[T: LiteralCoefficient](kind: typedesc[T]): PolynomialExpression[T] =
  ## Construct the variable over the given coefficient type.
  PolynomialExpression[T](coefficients: @[coefficient(T,0), coefficient(T,1)])

proc addLiteral[T](a,b: PolynomialExpression[T]): PolynomialExpression[T] =
  result.coefficients = newSeq[T](max(a.coefficients.len,b.coefficients.len))
  for i,v in a.coefficients: result.coefficients[i] = v
  for i,v in b.coefficients: result.coefficients[i] = result.coefficients[i]+v

proc subtractLiteral[T](a,b: PolynomialExpression[T]): PolynomialExpression[T] =
  result.coefficients = newSeq[T](max(a.coefficients.len,b.coefficients.len))
  for i,v in a.coefficients: result.coefficients[i] = v
  for i,v in b.coefficients: result.coefficients[i] = result.coefficients[i]-v

proc negateLiteral[T](a: PolynomialExpression[T]): PolynomialExpression[T] =
  result.coefficients = newSeq[T](a.coefficients.len)
  for i,v in a.coefficients: result.coefficients[i] = -v

proc multiplyLiteral[T](a,b: PolynomialExpression[T]): PolynomialExpression[T] =
  if a.coefficients.len == 0 or b.coefficients.len == 0: return
  let length = a.coefficients.len+b.coefficients.len-1
  if length > literalMaxCoefficients:
    raise newException(ValueError,"Polynomial literal exceeds 257 intermediate coefficients")
  result.coefficients = newSeq[T](length)
  for i,x in a.coefficients:
    for j,y in b.coefficients:
      result.coefficients[i+j] = result.coefficients[i+j]+x*y

proc powerLiteral[T](a: PolynomialExpression[T], exponent: static[int]): PolynomialExpression[T] =
  static: doAssert exponent in 0..32,"Polynomial literal exponent must be in 0..32"
  result = constant(coefficient(T,1))
  var factor = a
  var power = exponent
  while power > 0:
    if (power and 1) != 0:
      var next = multiplyLiteral(result,factor)
      result = move(next)
    power = power shr 1
    if power > 0:
      var squared = multiplyLiteral(factor,factor)
      factor = move(squared)

proc literalCoefficients[T](a: PolynomialExpression[T]): seq[T] = a.coefficients

template enableFpsLiterals*(F,C: typedesc) =
  ## Enable literal overloads for one seq-backed FPS type in the current scope.
  ## Any alias of the same seq type also sees these overloads in this scope.
  static: doAssert F is seq[C] and C is LiteralCoefficient
  proc `{}`(_:typedesc[F], values:varargs[C]): F {.inject.} = @values
  proc `{}`(_:typedesc[F], expression:PolynomialExpression[C]):F {.inject.} =
    literalCoefficients(expression)
  when C isnot int:
    proc `{}`(_:typedesc[F], values:openArray[int]): F {.inject.} =
      result = newSeq[C](values.len)
      for i,x in values: result[i] = coefficient(C,x)

  proc `+`(a,b:PolynomialExpression[C]):PolynomialExpression[C] {.inject.} = addLiteral(a,b)
  proc `-`(a,b:PolynomialExpression[C]):PolynomialExpression[C] {.inject.} = subtractLiteral(a,b)
  proc `-`(a:PolynomialExpression[C]):PolynomialExpression[C] {.inject.} = negateLiteral(a)
  proc `*`(a,b:PolynomialExpression[C]):PolynomialExpression[C] {.inject.} = multiplyLiteral(a,b)
  proc `^`(a:PolynomialExpression[C], e:static[int]):PolynomialExpression[C] {.inject.} = powerLiteral(a,e)
  proc `+`(a:C,b:PolynomialExpression[C]):PolynomialExpression[C] {.inject.} = addLiteral(constant(a),b)
  proc `+`(a:PolynomialExpression[C],b:C):PolynomialExpression[C] {.inject.} = addLiteral(a,constant(b))
  proc `-`(a:C,b:PolynomialExpression[C]):PolynomialExpression[C] {.inject.} = subtractLiteral(constant(a),b)
  proc `-`(a:PolynomialExpression[C],b:C):PolynomialExpression[C] {.inject.} = subtractLiteral(a,constant(b))
  proc `*`(a:C,b:PolynomialExpression[C]):PolynomialExpression[C] {.inject.} = multiplyLiteral(constant(a),b)
  proc `*`(a:PolynomialExpression[C],b:C):PolynomialExpression[C] {.inject.} = multiplyLiteral(a,constant(b))
