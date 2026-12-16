import atcoder/[convolution, modint]
import atcoder/extra/math/[quadratic_field, ntt_quadratic_field]

type
  Mint = modint998244353
  Q = Mint{5}

proc modintCase() =
  var a = newSeqOfCap[Mint](128)
  for i in 0 ..< 63: a.add Mint.init(i mod 5 + 1)
  let expected = convolution_naive(a,a)
  when compileOption("gc", "refc"):
    a.shallow()
  let alias = a
  when compileOption("gc", "refc"):
    doAssert a[0].addr == unsafeAddr(alias[0])
  let actual = convolution_fft(a,alias)
  echo "Modint ", actual == expected, " lengths ", a.len, " ", alias.len
  when not defined(observeLegacy):
    doAssert actual == expected and a.len == 63 and alias.len == 63

proc quadraticCase() =
  var a = newSeqOfCap[Q](128)
  for i in 0 ..< 63: a.add Q.init(i mod 5 + 1, i mod 7)
  let expected = ntt_quadratic_field.multiply_naive(a,a)
  when compileOption("gc", "refc"):
    a.shallow()
  let alias = a
  when compileOption("gc", "refc"):
    doAssert a[0].addr == unsafeAddr(alias[0])
  let actual = ntt_quadratic_field.multiply_fft(a,alias)
  echo "QF ", actual == expected, " lengths ", a.len, " ", alias.len
  when not defined(observeLegacy):
    doAssert actual == expected and a.len == 63 and alias.len == 63

modintCase()
quadraticCase()
