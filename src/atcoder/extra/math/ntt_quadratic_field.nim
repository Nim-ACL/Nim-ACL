when not declared ATCODER_NTT_QUADRATIC_FIELD_HPP:
  const ATCODER_NTT_QUADRATIC_FIELD_HPP* = 1
  import atcoder/[element_concepts, internal_math, modint]
  import atcoder/convolution
  import atcoder/extra/math/quadratic_field
  import atcoder/internal_bit

  proc inplace_fft*[T: QF](a: var seq[T]) =
    type mint = T.T
    var a0, b0 = newSeqOfCap[mint](a.len)
    for i in 0 ..< a.len:
      a0.add a[i].a
      b0.add a[i].b
    a0.butterfly()
    b0.butterfly()
    a = newSeqOfCap[T](a0.len)
    for i in 0 ..< a0.len:
      a.add T.init(a0[i], b0[i])
  proc fft*[T:QF](a:seq[T]):seq[T] =
    result = a
    result.inplace_fft()
  proc inplace_ifft*[T: QF](a: var seq[T]) =
    type mint = T.T
    var a0, b0 = newSeqOfCap[mint](a.len)
    for i in 0 ..< a.len:
      a0.add a[i].a
      b0.add a[i].b
    a0.butterflyInv()
    b0.butterflyInv()
    a = newSeqOfCap[T](a0.len)
    for i in 0 ..< a0.len:
      a.add T.init(a0[i], b0[i])
  proc ifft*[T: QF](a:seq[T], td:typedesc[T]):auto =
    result = a
    result.inplace_ifft()
  proc inplace_partial_dot*[T: QF](
      a: var seq[T], b: seq[T], p: Slice[int], _: typedesc[T]) =
    for i in p:
      a[i] *= b[i]

  proc dot*[T: QF](a, b: seq[T], _: typedesc[T]): seq[T] =
    result = newSeqOfCap[T](a.len)
    for i in 0 ..< a.len:
      result.add a[i] * b[i]

  proc dot*(a, b:auto, T:typedesc[FiniteFieldElem]):auto = # TODO: このdotがorcでばぐる特にaを変数ではなくfft(f)みたいに関数で読んだ場合
    result = newSeqOfCap[T](a.len)
    for i in 0 ..< a.len:
      result.add a[i] * b[i]
  proc inplace_partial_dot*(a:var auto, b:auto, p:Slice[int], T:typedesc[FiniteFieldElem]) =
    for i in p:
      a[i] *= b[i]
  proc multiply_fft*[T:QF](a, b:seq[T]):seq[T] =
    if a.len == 0 or b.len == 0: return
    let (n, m) = (a.len, b.len)
    if n > high(int) - (m - 1):
      raise newException(ValueError, "quadratic convolution length is not representable")
    let needed = n + (m - 1)
    type Mint = T.T
    let maxLength = 1 shl bsf(Mint.mod - 1)
    if needed > maxLength:
      raise newException(ValueError, "quadratic direct NTT capacity exceeded")
    let z = 1 shl ceil_pow2(needed)
    var paddedA = newSeq[T](z)
    var paddedB = newSeq[T](z)
    for i in 0..<n: paddedA[i] = a[i]
    for i in 0..<m: paddedB[i] = b[i]
    var
      a0 = fft(paddedA)
      b0 = fft(paddedB)
    for i in 0 ..< a0.len:
      a0[i] *= b0[i]
    result = a0.ifft(T)
    result.setLen(needed)
    let iz = T.init(z).inv()
    for i in 0 ..< result.len: result[i] *= iz
  proc multiply_naive*[T:QF](a, b:seq[T]):seq[T] =
    if a.len == 0 or b.len == 0: return
    result = newSeq[T](a.len + b.len - 1)
    for i in 0 ..< a.len:
      for j in 0 ..< b.len:
        result[i + j] += a[i] * b[j]
  proc multiply*[T:QF](a, b:seq[T]):seq[T] =
    if min(a.len, b.len) <= 60: return multiply_naive(a, b)
    type Mint = T.T
    when Mint is ModInt:
      when Mint is StaticModInt:
        const supportsDirect = is_prime_constexpr(Mint.mod) and bsf(Mint.mod - 1) >= 2
      else:
        const supportsDirect = false
      when not supportsDirect:
        raise newException(ValueError, "quadratic direct NTT requires a supported static prime; select a split provider")
      else:
        return multiply_fft(a, b)
    else:
      return multiply_fft(a, b)

  proc inplace_fft_doubling*[T:QF](a:var seq[T]) =
    let M = a.len
    var b = a
    type Mint = T.T
    const fftInfo = initFFTInfo[Mint]()
    inplace_ifft(b)
    let
      invLength = Mint.init(M).inv()
      zeta = T.init(fftInfo.g).pow((Mint.mod - 1) div (M shl 1)).a
    var factor = invLength
    for value in b.mitems:
      value.a *= factor
      value.b *= factor
      factor *= zeta
    inplace_fft(b)
    a &= b
  proc fft_doubling*[T:QF](a:seq[T]):seq[T] =
    result = a
    result.inplace_fft_doubling()
