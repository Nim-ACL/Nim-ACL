import atcoder/modint
import atcoder/extra/math/quadratic_field
when defined(onlyNormal):
  import atcoder/extra/math/ntt
elif defined(onlyQf):
  import atcoder/extra/math/ntt_quadratic_field
elif defined(reverseImport):
  import atcoder/extra/math/ntt_quadratic_field
  import atcoder/extra/math/ntt
else:
  import atcoder/extra/math/ntt
  import atcoder/extra/math/ntt_quadratic_field

type
  Mint = modint998244353
  Crt = modint1000000007
  Q = Mint{5}

when not defined(onlyQf):
  import atcoder/extra/math/formal_power_series
  proc runNormal[T]() =
    let a = @[T.init(1), T.init(2), T.init(0), T.init(0)]
    let b = @[T.init(3), T.init(4), T.init(0), T.init(0)]
    let za = fft(a)
    let zb = fft(b)
    let zc = dot(za, zb, T)
    doAssert ifft(zc,T) == @[T.init(3), T.init(10), T.init(8), T.init(0)]
    var scratch = fft(a)
    inplace_partial_dot(scratch, zb, 0..3, T)
    doAssert scratch == zc
    doAssert ifft(za,T)==a
    let f = @[T.init(1), T.init(2), T.init(0), T.init(0)]
    doAssert f.inv(4) == @[T.init(1), T.init(-2), T.init(4), T.init(-8)]
    when defined(probeExp):
      let e = @[T.init(0), T.init(1), T.init(0), T.init(0)]
      let actual = e.exp(4)
      let expected = @[T.init(1), T.init(1), T.init(2).inv(), T.init(6).inv()]
      echo T.mod, " exp actual ", actual, " expected ", expected
      doAssert actual == expected
  runNormal[Mint]()
  runNormal[Crt]()
  echo "normal direct and CRT matched"

when not defined(onlyNormal):
  let a = @[Q.init(1, 2), Q.init(2), Q.init(0), Q.init(0)]
  let b = @[Q.init(3), Q.init(4, 1), Q.init(0), Q.init(0)]
  let za = fft(a)
  let zb = fft(b)
  let zc = dot(za, zb, Q)
  let expected = @[a[0]*b[0],a[0]*b[1]+a[1]*b[0],a[1]*b[1],Q.init(0)]
  let back=ifft(zc,Q)
  for i in 0..<4: doAssert back[i] == expected[i]*Q.init(4)
  var partial=fft(a)
  inplace_partial_dot(partial,zb,1..2,Q)
  for i in 0..<4: doAssert partial[i] == (if i in 1..2: zc[i] else: za[i])
  echo "quadratic spectrum matched"
