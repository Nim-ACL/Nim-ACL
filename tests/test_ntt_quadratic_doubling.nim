import atcoder/modint
import atcoder/extra/math/[quadratic_field, ntt_quadratic_field]

type Mint = modint998244353
type Coefficient = QF[Mint, 5]

proc directSpectrum(a: seq[Coefficient], len: int): seq[Coefficient] =
  let root = Mint(3).pow((998244353-1) div len)
  result = newSeq[Coefficient](len)
  for k in 0..<len:
    var
      source = k
      index = 0
      bits = len
    while bits > 1:
      index = 2*index + (source and 1)
      source = source shr 1
      bits = bits shr 1
    for j, value in a:
      let scalar = root.pow(j*index)
      result[k].a += value.a * scalar
      result[k].b += value.b * scalar

for n in [1,2,4,8,16]:
  var a = newSeq[Coefficient](n)
  for i in 0..<n: a[i] = Coefficient.init(i*i+1,4*i-2)
  let spectrum = directSpectrum(a,n)
  doAssert fft(a) == spectrum
  let expected = directSpectrum(a,2*n)
  var mutated = spectrum
  inplace_fft_doubling(mutated)
  doAssert mutated == expected
  doAssert fft_doubling(spectrum) == expected
  doAssert spectrum == directSpectrum(a,n)
