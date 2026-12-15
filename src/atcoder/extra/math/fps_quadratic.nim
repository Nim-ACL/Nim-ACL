when not declared ATCODER_FPS_QUADRATIC_HPP:
  const ATCODER_FPS_QUADRATIC_HPP* = 1

  import std/bitops
  import atcoder/[convolution, internal_math, modint]
  import atcoder/extra/math/[formal_power_series, ntt, quadratic_field]

  const quadraticCrtMaxLength = 1 shl 24

  template canUseQuadraticDirectNtt(T: typedesc): bool =
    when T.isStatic:
      is_prime_constexpr(T.mod) and countTrailingZeroBits(T.mod - 1) >= 2
    else:
      false

  type QuadraticConvolution = enum
    naiveQuadratic, directQuadratic, crtQuadratic

  proc chooseQuadraticConvolution[T: ModInt](_: typedesc[T], aLen, bLen: int):
      QuadraticConvolution =
    if aLen > high(int) - (bLen - 1):
      raise newException(ValueError, "quadratic convolution length is not representable")
    let needed = aLen + bLen - 1
    if min(aLen, bLen) <= 60:
      return naiveQuadratic
    when canUseQuadraticDirectNtt(T):
      const directLimit = 1 shl countTrailingZeroBits(T.mod - 1)
      if needed <= directLimit:
        return directQuadratic
    # The smallest auxiliary NTT capacity is 2^24. At that output length
    # min(aLen, bLen) <= 2^23, so residues below 2^31 give sums below 2^85.
    # The product of the three CRT primes is greater than 2^85.
    if needed > quadraticCrtMaxLength or T.mod <= 1 or T.mod > int(high(int32)):
      raise newException(ValueError, "no compatible quadratic convolution provider for this modulus and length")
    return crtQuadratic

  proc quadraticBaseConvolution[T: ModInt](a, b: seq[T]; provider: QuadraticConvolution): seq[T] =
    case provider
    of naiveQuadratic:
      convolution.convolution_naive(a, b)
    of directQuadratic:
      when canUseQuadraticDirectNtt(T):
        convolution.convolution_fft(a, b)
      else:
        raise newException(ValueError, "no direct quadratic NTT provider for this modulus")
    of crtQuadratic:
      ntt.convolution(ArbitraryModConvolution, a, b)

  proc checkQuadraticReciprocalLength[T: ModInt](_: typedesc[T], n: int) =
    when T.isStatic and countTrailingZeroBits(T.mod - 1) >= 20:
      const limit = 1 shl countTrailingZeroBits(T.mod - 1)
      if not is_prime_constexpr(T.mod) or n > limit:
        raise newException(ValueError, "quadratic FPS inverse exceeds the selected direct NTT provider")
    else:
      if T.mod <= 1 or T.mod > int(high(int32)) or n > quadraticCrtMaxLength:
        raise newException(ValueError, "quadratic FPS inverse exceeds the selected arbitrary-modulus provider")

  proc coefficientParts[T; D: static[int]](f: seq[QF[T,D]]; n: int):
      tuple[re, radical: seq[T]] =
    let count = min(f.len,n)
    result.re = newSeqOfCap[T](count)
    result.radical = newSeqOfCap[T](count)
    for i in 0..<count:
      result.re.add(f[i].a)
      result.radical.add(f[i].b)

  proc multiplyQuadraticSplit*[T; D: static[int]](
      f,g: seq[QF[T,D]]): seq[QF[T,D]] =
    static: doAssert T is ModInt, "split multiplication requires a Modint base"
    if f.len == 0 or g.len == 0: return
    let provider = chooseQuadraticConvolution(T, f.len, g.len)
    let (a,b) = coefficientParts(f, f.len)
    let (c,e) = coefficientParts(g, g.len)
    let u = quadraticBaseConvolution(a,c,provider)
    let v = quadraticBaseConvolution(b,e,provider)
    var ab = newSeq[T](a.len)
    var ce = newSeq[T](c.len)
    for i in 0..<a.len: ab[i] = a[i] + b[i]
    for i in 0..<c.len: ce[i] = c[i] + e[i]
    let w = quadraticBaseConvolution(ab,ce,provider)
    let radicand = T.init(D)
    result = newSeqOfCap[QF[T,D]](u.len)
    for i in 0..<u.len:
      result.add(QF[T,D].init(u[i] + v[i] * radicand, w[i] - u[i] - v[i]))

  proc inv*[T; D: static[int]](f: seq[QF[T,D]]; deg = -1): seq[QF[T,D]] =
    ## Inverse of A+B√D via the ordinary base-coefficient FPS inverse.
    ## The constant coefficient of A²-DB² must be a unit.
    static: doAssert T is ModInt, "quadratic series inverse requires a Modint base"
    let n = if deg == -1: f.len else: deg
    if n < 0: raise newException(ValueError, "negative series degree")
    if n == 0: return
    if f.len == 0: raise newException(ValueError, "series has no constant coefficient")
    let radicand = T.init(D)
    let constant = f[0].a * f[0].a - f[0].b * f[0].b * radicand
    if constant * constant.inv() != T.init(1):
      raise newException(ValueError, "quadratic series constant must be a unit")

    checkQuadraticReciprocalLength(T, n)
    let count = min(f.len, n)
    let normProvider = chooseQuadraticConvolution(T, count, count)
    let productProvider = chooseQuadraticConvolution(T, count, n)
    let (a,b) = coefficientParts(f,n)
    var norm = quadraticBaseConvolution(a,a,normProvider)
    let squaredB = quadraticBaseConvolution(b,b,normProvider)
    norm.setLen(min(norm.len,n))
    for i in 0..<norm.len:
      norm[i] -= radicand * squaredB[i]
    let reciprocal = formal_power_series.inv(norm,n)
    let re = quadraticBaseConvolution(a,reciprocal,productProvider)
    let im = quadraticBaseConvolution(b,reciprocal,productProvider)
    result = newSeqOfCap[QF[T,D]](n)
    for i in 0..<n:
      result.add(QF[T,D].init(re[i],-im[i]))
