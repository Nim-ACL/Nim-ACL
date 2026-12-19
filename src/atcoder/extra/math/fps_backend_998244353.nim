import atcoder/modint
import atcoder/extra/math/[formal_power_series, ntt]

type
  Mint* = modint998244353
  Direct998* = object
  Fps998* = seq[Mint]
const maxTransform = 1 shl 23

static: doAssert Mint.hasFFT()

proc product998*(a,b: Fps998): Fps998 =
  if a.len == 0 or b.len == 0: return @[]
  if a.len > maxTransform or b.len > maxTransform - a.len + 1:
    raise newException(ValueError, "Direct998 convolution exceeds its transform capacity")
  ntt.multiply(a,b)

proc checkPrecision(a: Fps998, degree: int) =
  # Conservative: reserve room for a transform of length 2*degree.
  if degree <= 0 or degree > maxTransform div 2 or a.len > degree:
    raise newException(ValueError, "Need positive precision <= 2^22 and len <= precision")

proc inverseLocal(a: Fps998, degree: int): Fps998 =
  checkPrecision(a,degree)
  if a.len == 0 or a[0] == Mint.init(0):
    raise newException(ValueError,"FPS inverse requires a unit constant coefficient")
  a.inv(degree)

proc exponentialLocal(a: Fps998, degree: int): Fps998 =
  checkPrecision(a,degree)
  if a.len == 0 or a[0] != Mint.init(0):
    raise newException(ValueError,"FPS exponential requires a stored zero constant coefficient")
  a.exp(degree)

proc logarithmLocal(a: Fps998, degree: int): Fps998 =
  checkPrecision(a,degree)
  if a.len == 0 or a[0] != Mint.init(1):
    raise newException(ValueError,"FPS logarithm requires constant coefficient one")
  a.log(degree)

proc powerLocal(a: Fps998, k, degree: int): Fps998 =
  checkPrecision(a,degree)
  if a.len == 0 or k < 0:
    raise newException(ValueError,"FPS power requires stored coefficients and a nonnegative exponent")
  a.pow(k,degree)

proc inverse*(_: typedesc[Direct998], a: Fps998, degree: int): Fps998 =
  inverseLocal(a,degree)

proc exponential*(_: typedesc[Direct998], a: Fps998, degree: int): Fps998 =
  exponentialLocal(a,degree)

proc logarithm*(_: typedesc[Direct998], a: Fps998, degree: int): Fps998 =
  logarithmLocal(a,degree)

proc power*(_: typedesc[Direct998], a: Fps998, k, degree: int): Fps998 =
  powerLocal(a,k,degree)

proc product*(_: typedesc[Direct998], a,b: Fps998): Fps998 = product998(a,b)
