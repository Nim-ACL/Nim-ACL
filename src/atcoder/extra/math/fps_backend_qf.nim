import atcoder/modint
import atcoder/extra/math/[formal_power_series, quadratic_field, ntt_quadratic_field, fps_quadratic, ntt]

type
  Quad* = modint998244353{5}
  DirectQf* = object
  FpsQf* = seq[Quad]
const maxTransform = 1 shl 23

static: doAssert Quad.hasFFT()

proc product*(_: typedesc[DirectQf], a,b: FpsQf): FpsQf =
  if a.len == 0 or b.len == 0: return @[]
  if a.len > maxTransform or b.len > maxTransform - a.len + 1:
    raise newException(ValueError, "DirectQf convolution exceeds its transform capacity")
  ntt_quadratic_field.multiply(a,b)

proc inverseLocal(a: FpsQf, degree: int): FpsQf =
  if degree <= 0 or degree > maxTransform div 2 or a.len == 0 or a.len > degree:
    raise newException(ValueError, "Need stored coefficients within precision up to 2^22")
  let norm = a[0].a*a[0].a - a[0].b*a[0].b*modint998244353.init(5)
  if norm == modint998244353.init(0):
    raise newException(ValueError, "QF inverse requires an invertible constant norm")
  fps_quadratic.inv(a,degree)

proc inverse*(_: typedesc[DirectQf], a: FpsQf, degree: int): FpsQf =
  inverseLocal(a,degree)
