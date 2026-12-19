when not declared ATCODER_CHIRPZ_HPP:
  const ATCODER_CHIRPZ_HPP* = 1
  import atcoder/[internal_math, modint]
  import atcoder/extra/math/formal_power_series
  import atcoder/extra/math/polynomial
  import atcoder/extra/math/quadratic_field
  import std/[algorithm, math, sequtils]
  # f(A W^0), f(A W^1), ..., f(A W^{N-1}) を返す
  proc ChirpZ*[mint](f:FormalPowerSeries[mint], W: mint, N: int, A: mint): FormalPowerSeries[mint] =
    mixin init, inv
    const
      ０ = mint.init(0)
      １ = mint.init(1)
    var
      f = f
      N = N
    if N == -1: N = f.len
    if f.len == 0 or N == 0:
      return initFormalPowerSeries[mint](N)
    if f.len == 1:
      return newSeqWith(N, f[0])
    if N == 1:
      return @[polynomial.eval[mint](seq[mint](f), A)]
    if W != ０:
      when mint is ModInt:
        when not (mint.isStatic and is_prime_constexpr(mint.mod)):
          if gcd(W.val, mint.mod) != 1:
            raise newException(ValueError, "ChirpZ requires an invertible nonzero ratio")
      elif mint is quadratic_field.QF:
        type Base = typeof(W.a)
        when Base is ModInt:
          let norm = W.a * W.a - W.b * W.b * mint.d
          if gcd(norm.val, Base.mod) != 1:
            raise newException(ValueError, "ChirpZ requires an invertible quadratic norm")
    let M = f.len
    if A != mint.init(1):
      var x = mint.init(1)
      for i in 0 ..< M:  f[i] *= x; x *= A
    if W == ０:
      var F = newSeqWith(N, f[0])
      for i in 1 ..< M: F[0] += f[i]
      return F
    # Guard the full convolution length before constructing its operands.
    if M > high(int) - (M - 1) or N > high(int) - (M + (M - 1)):
      raise newException(ValueError, "ChirpZ convolution length is not representable")
    var
      wc = initFormalPowerSeries[mint](N + M)
      iwc = initFormalPowerSeries[mint](max(N, M))
      ws = １
      iW = W.inv()
      iws = １
    wc[0] = １; iwc[0] = １
    for i in 1 ..< N + M: wc[i] = ws * wc[i - 1]; ws *= W
    for i in 1 ..< max(N, M): iwc[i] = iws * iwc[i - 1]; iws *= iW
    for i in 0 ..< M: f[i] *= iwc[i]
    f.reverse
    var
      g = formal_power_series.`*`(f, wc)
      F = g[M - 1 ..< M + N - 1]
    for i in 0 ..< N: F[i] *= iwc[i]
    return F
  proc ChirpZ*[mint](f:FormalPowerSeries[mint], W: mint, N = -1): FormalPowerSeries[mint] =
    mixin init
    ChirpZ(f, W, N, mint.init(1))
