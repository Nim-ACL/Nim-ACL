when not declared ATCODER_FORMAL_POWER_SERIES:
  const ATCODER_FORMAL_POWER_SERIES* = 1
  
  import std/sequtils, std/strformat, std/options, std/macros, std/tables, std/algorithm
  import atcoder/[element_concepts, modint]
  from std/bitops import fastLog2

  type FormalPowerSeries*[T:FieldElem] = seq[T]
  type Poly*[T:FieldElem] = FormalPowerSeries[T]
  type FPS*[T:FieldElem] = FormalPowerSeries[T]

  proc toStr*[T](f:FormalPowerSeries[T]): string {.inline.} =
    for i, coefficient in f:
      if i > 0: result.add '+'
      result.add $coefficient
      result.add " x^"
      result.add $i
  type hasFFTC* = concept x, var v, type T
    fft(@[v])


  template hasFFT*(T:typedesc):bool =
    type hasFFTC = concept x
      fft(@[x])
    T is hasFFTC

  template initFormalPowerSeries*[T:FieldElem](n:int):FormalPowerSeries[T] =
    block:
      FormalPowerSeries[T](newSeq[T](n))
  template initFormalPowerSeries*[T:FieldElem](data:seq[int or float]):FormalPowerSeries[T] =
    block:
      var result = newSeq[T](data.len)
      for i, it in data:
        result[i] = T(it)
      FormalPowerSeries[T](result)
  template initFormalPowerSeries*[T:FieldElem;n:static[int]](data:array[n, int or float]):FormalPowerSeries[T] =
    block:
      let coefficients = data
      var values = newSeq[T](coefficients.len)
      for i, coefficient in coefficients.pairs:
        values[i - low(coefficients)] = T(coefficient)
      FormalPowerSeries[T](values)

  template initFormalPowerSeries*[T:FieldElem](data:seq[T]):FormalPowerSeries[T] =
    block:
      data

  template init*[T:FieldElem](self:typedesc[FormalPowerSeries[T]], data:typed):auto =
    initFormalPowerSeries[T](data)

  # {{{ sparseFormalPowerSeries

  type SparseFormalPowerSeries*[T:FieldElem] = seq[tuple[d:int, c:T]] # sorted ascending order

#  converter toSparseFormalPowerSeries*[XI, T](a:array[XI, (int, T)]):SparseFormalPowerSeries[T] = a.toSeq()

  # SparseMonomial {{{
  type Monomial*[T] = object
    c:T
    d:int
  
  proc initVar*[T](c = 1, d = 1):SparseFormalPowerSeries[T] = @[(d:d, c:T(c))]
  
  proc `^`*[T](f:SparseFormalPowerSeries[T], n:int):SparseFormalPowerSeries[T] =
    assert f.len == 1
    result.add(f[0])
    result[0].d *= n
    if f[0].c != T.init(1): result[0].c = result[0].c ^ n
  
#  converter toSFPS*[T](f:Monomial[T]):SparseFormalPowerSeries[T] = @[(f.d,f.c)]

#  proc `+`*[T](f, g: Monomial[T]):SparseFormalPowerSeries[T] =
#    return toSFPS(f) + toSFPS(g)

  # }}}
  converter toSFPS*[T](f:Table[int, T]):SparseFormalPowerSeries[T] =
    var a: SparseFormalPowerSeries[T]
    for (d, c) in f.pairs:
      var p = (d:d, c:c)
      a.add p
    a.sort do (x, y:(int, T)) -> int:
      cmp(x[0], y[0])
    return a

  #converter tableToSFPS*[T](f:Table[int, T]):SparseFormalPowerSeries[T] =
  #  f.toSFPS()

#  converter toSFPS*[T](a:T):SparseFormalPowerSeries[T] = @[(0, a)]
  proc deg*[T](a:SparseFormalPowerSeries[T]):int =
    if a.len == 0: return int.low
    else: return a[^1].d
  proc `+=`*[T](a:var SparseFormalPowerSeries[T], b:SparseFormalPowerSeries[T]) =
    var r:SparseFormalPowerSeries[T]
    var i, j = 0
    while i < a.len or j < b.len:
      if i < a.len and j < b.len and a[i].d == b[j].d:
        r.add((a[i].d, a[i].c + b[j].c))
        i.inc;j.inc
      else:
        if j == b.len or (i < a.len and a[i].d < b[j].d):
          r.add(a[i]);i.inc
        else:
          r.add(b[j]);j.inc
    swap(r, a)
  proc `+=`*[T](a:var SparseFormalPowerSeries[T], b:T) = a += @[(0, b)]
  proc `+=`*[T](a:var FormalPowerSeries[T], b:SparseFormalPowerSeries[T]) =
    for p in b:
      while a.len <= p.d: a.add(T.init(0))
      a[p.d] += p.c
  proc `-=`*[T](a:var SparseFormalPowerSeries[T], b:SparseFormalPowerSeries[T]) =
    var r:SparseFormalPowerSeries[T]
    var i, j = 0
    while i < a.len or j < b.len:
      if i < a.len and j < b.len and a[i].d == b[j].d:
        r.add((a[i].d, a[i].c - b[j].c))
        i.inc;j.inc
      else:
        if j == b.len or (i < a.len and a[i].d < b[j].d):
          r.add(a[i]);i.inc
        else:
          r.add((b[j].d, -b[j].c));j.inc
    swap(r, a)
  proc `-=`*[T](a:var SparseFormalPowerSeries[T], b:T) = a -= @[(0, b)]
  proc `-=`*[T](a:var FormalPowerSeries[T], b:SparseFormalPowerSeries[T]) =
    for p in b:
      while a.len <= p.d: a.add(T.init(0))
      a[p.d] -= p.c

  proc `*`*[T](a:FormalPowerSeries[T], b:SparseFormalPowerSeries[T], deg = -1):FormalPowerSeries[T] =
    var deg = deg
    if deg == -1:
      let bdeg = b[^1].d
      deg = a.len + bdeg
    result = initFormalPowerSeries[T](deg)
    for (j, c) in b:
      for i in 0 ..< a.len:
        let k = i + j
        if k < deg: result[k] += a[i] * c
  proc `*`*[T](a:SparseFormalPowerSeries[T], b:FormalPowerSeries[T], deg = -1):FormalPowerSeries[T] =
    var deg = deg
    if deg == -1:
      let adeg = a[^1].d
      deg = b.len + adeg
    result = initFormalPowerSeries[T](deg)
    for (i, c) in a:
      for j in 0 ..< b.len:
        let k = i + j
        if k < deg: result[k] += c * b[j]

  proc `*=`*[T](a:var SparseFormalPowerSeries[T], b:SparseFormalPowerSeries[T], deg = -1) =
    var r = initTable[int,T]()
    for (i, c0) in a:
      for (j, c1) in b:
        let k = i + j
        if deg != -1 and k >= deg: continue
        if k notin r: r[k] = T.init(0)
        r[k] += c0 * c1
    var rs = SparseFormalPowerSeries[T](r)
    swap(rs, a)
  proc `*=`*[T](a:var SparseFormalPowerSeries[T], b:T) =
    for (i, c) in a.mitems:
      c = c * b
  proc `*`*[T](a:SparseFormalPowerSeries[T], b:T):SparseFormalPowerSeries[T] =
    result = a
    result *= b
  proc `*`*[T](b:T, a:var SparseFormalPowerSeries[T]):SparseFormalPowerSeries[T] =
    result = a
    for (i, c) in result.mitems:
      c = b * c

  macro declareSparseFormalPowerSeriesOperators(op) =
    fmt"""proc `{op}`*[T](self:SparseFormalPowerSeries[T];r:SparseFormalPowerSeries[T] or T):SparseFormalPowerSeries[T] = result = self;result {op}= r
proc `{op}`*[T](self: not SparseFormalPowerSeries and not Monomial, r:SparseFormalPowerSeries[T]):SparseFormalPowerSeries[T] = result = @[(0, T(self))];result {op}= r""".parsestmt

  declareSparseFormalPowerSeriesOperators(`+`)
  declareSparseFormalPowerSeriesOperators(`-`)
  declareSparseFormalPowerSeriesOperators(`*`)

  proc divMod*[T](a: FormalPowerSeries[T], b:SparseFormalPowerSeries[T]):(FormalPowerSeries[T], FormalPowerSeries[T]) =
    mixin inv
    var a = a
    let
      max_deg = b[^1][0]
      inv_max_coef = b[^1][1].inv
    var q = initFormalPowerSeries[T](a.len - max_deg)
    for i in countdown(q.len - 1, 0):
      q[i] = a[i + max_deg] * inv_max_coef
      for (d, v) in b:
        a[i + d] -= q[i] * v
    return (q, a[0..<max_deg])
  proc `div`*[T:FieldElem](a: FormalPowerSeries[T], b:SparseFormalPowerSeries[T]):auto = a.divMod(b)[0]
  proc `mod`*[T:FieldElem](a: FormalPowerSeries[T], b:SparseFormalPowerSeries[T]):auto = a.divMod(b)[1]


  import atcoder/extra/other/format_expression
  import std/strutils

  macro initFPSMacro(T:typed, s:static[string]):untyped =
    var
      varName = "initVar[" & T.getTypeInst.repr & "]()"
      a: seq[string]
    for s in formatExpression(s):
      if s == "x":
        a.add varName
      else:
        a.add s
    parseStmt(a.join(" "))
  
  template initFPS*[T](s: static[string]):FormalPowerSeries[T] =
    var a: FormalPowerSeries[T] = initFPSMacro(T, s)
    a
  
  proc init*[T](_:typedesc[FormalPowerSeries[T]], s:static[string]): FormalPowerSeries[T] =
    initFPS[T](s)


  proc EQUAL*[T](a, b:T):bool =
    when T is hasInf:
      return (abs(a - b) < T(0.0000001))
    else:
      return a == b

  macro revise*(a, b) =
    parseStmt(fmt"""let {a.repr} = if {a.repr} == -1: {b.repr} else: {a.repr}""")
  proc shrink*[T](self: var FormalPowerSeries[T]) =
    while self.len > 0 and EQUAL(self[^1], T(0)): discard self.pop()
  proc resize*[T](self: var FormalPowerSeries[T], n:int, v:T = T.init(0)) =
    mixin setLen
    let l = self.len
    self.setLen(n)
    if l < n:
      self.fill(l, n - 1, v)

  converter toFPS*[T](f:Monomial[T]):FormalPowerSeries[T] =
    result = newSeq[T](f.d + 1)
    result[f.d] = f.c
  converter toFPS*[T](f:SparseFormalPowerSeries[T]):FormalPowerSeries[T] =
    let d = f.deg
    if d < 0: return
    result.resize(d + 1)
    result.fill(T(0))
    for p in f: result[p.d] += p.c
  template `{}`*(a:typedesc, x:typed):typedesc =
    FormalPowerSeries[a]
  template useFPSTemplate*(T:typedesc, F, x:untyped) =
    proc `F`*(a:int, n = -1):FormalPowerSeries[T] =
      result = initFormalPowerSeries[T](@[a])
      if n >= 0: result.resize(n)
    proc `F`*(a:T, n = -1):FormalPowerSeries[T] =
      result = initFormalPowerSeries[T](@[a])
      if n >= 0: result.resize(n)
    proc `F`*(a:seq, n = -1):FormalPowerSeries[T] =
      result = initFormalPowerSeries[T](a)
      if n >= 0: result.resize(n)
    proc `F`*[n:static[int];U](a:array[n, U], n = -1):FormalPowerSeries[T] =
      result = initFormalPowerSeries[T](a)
      if n >= 0: result.resize(n)
    proc `F`*(f:SparseFormalPowerSeries[T], n = -1):FormalPowerSeries[T] =
      result = f
      if n >= 0: result.resize(n)
    proc `F`*(f:FormalPowerSeries[T], n = -1):FormalPowerSeries[T] =
      result = f
      if n >= 0: result.resize(n)
    proc `F`*(f:static[string], n = -1):FormalPowerSeries[T] =
      result = initFPS[T](f)
      if n >= 0: result.resize(n)
    var `x` {.inject.} = initVar[T]()
  macro useFPS*(a, F:untyped) =
    let
      T = a[0]
      x = a[1]
    quote do:
      useFPSTemplate(`T`, `F`, `x`)

#  proc `+`*[T](f, g: Monomial[T]):FormalPowerSeries[T] =
#    return toFPS(f) + toFPS(g)
  
  proc `*`*[T](f, g:Monomial[T]):Monomial[T] =
    result.c = f.c * g.c
    result.d = f.d + g.d
  proc `*`*[T](a:T, f:Monomial[T]):Monomial[T] =
    result = f
    result.c *= a
  proc `*`*[T](a:SomeInteger, f:Monomial[T]):Monomial[T] =
    result = f
    result.c *= T.init(a)

  # operators +=, -=, *=, mod=, -, /= {{{
  proc updateDenseMod998(dst, src: ptr UncheckedArray[StaticModInt[998244353]];
                         n: int; subtract: static bool) {.noinline.} =
    type Mint = StaticModInt[998244353]
    const modulus = 998244353'u32
    for i in 0..<n:
      let x = dst[i].val.uint32
      let y = src[i].val.uint32
      let z = (when subtract: x + modulus - y else: x + y)
      let correction = modulus and (0'u32 - uint32(z >= modulus))
      dst[i] = Mint.raw(z - correction)

  template updateDenseFPS(self, r, T, subtract: untyped) =
    if r.len > self.len: self.setlen(r.len)
    when T is StaticModInt[998244353]:
      # A seq is not a slice. Aliased valid seq operands start at the same
      # coefficient, and both reads occur before writing that coefficient.
      if r.len != 0:
        let dst = cast[ptr UncheckedArray[T]](addr self[0])
        let src = cast[ptr UncheckedArray[T]](unsafeAddr r[0])
        updateDenseMod998(dst, src, r.len, subtract)
    else:
      for i in 0..<r.len:
        when subtract: self[i] -= r[i]
        else: self[i] += r[i]

  proc `+=`*[T](self: var FormalPowerSeries[T], r:FormalPowerSeries[T]) =
    updateDenseFPS(self, r, T, false)
  proc `+=`*[T](self: var FormalPowerSeries[T], r:T) =
    if self.len == 0: self.setlen(1)
    self[0] += r
  
  proc `-=`*[T](self: var FormalPowerSeries[T], r:FormalPowerSeries[T]) =
    updateDenseFPS(self, r, T, true)
#    self.shrink()
  proc `-=`*[T](self: var FormalPowerSeries[T], r:T) =
    if self.len == 0: self.setlen(1)
    self[0] -= r
#    self.shrink()

  proc `*=`*[T](self: var FormalPowerSeries[T], v:T) = self.applyIt(it * v)

  proc mult_naive*[T](a, b:FormalPowerSeries[T]):FormalPowerSeries[T] =
    result = initFormalPowerSeries[T](a.len + b.len - 1)
    for i in 0..<a.len:
      for j in 0..<b.len:
        result[i + j] += a[i] * b[j]
  proc div_naive*[T](a, b:FormalPowerSeries[T], deg = -1):FormalPowerSeries[T] =
    mixin inv
    var deg = if deg == -1: a.len else: deg
    result = newSeq[T](deg)
    # a = b * result
    var b0inv = b[0].inv
    for i in 0 ..< deg:
      var u = a[i]
      for j in 1 ..< min(i + 1, b.len):
        u -= b[j] * result[i - j]
      u *= b0inv
      result[i] = u

  proc `*=`*[T](self: var FormalPowerSeries[T],  r: FormalPowerSeries[T]) =
    if self.len == 0 or r.len == 0:
      self.setlen(0)
    else:
      # Compute before replacing self. Nim 1.6 ARC/ORC can destroy self
      # before a call in a direct self = multiply(self, r) assignment.
      var product: FormalPowerSeries[T]
      when T.hasFFT:
        mixin multiply
        product = multiply(self, r)
      else:
        static:
          echo("Warning: multiply is slow, please write import atcoder/extra/math/ntt")
        product = mult_naive(self, r)
      self = move(product)

  proc `mod=`*[T](self: var FormalPowerSeries[T], r:FormalPowerSeries[T]) =
    self -= (self div r) * r
    self.resize(r.len - 1)
    self.shrink()
  #proc `divMod`*[T](self, r: FormalPowerSeries[T]):(FPS[T], FPS[T]) =
  #  var self = self
  #  let q = self div r
  #  self -= q * r
  #  self.resize(r.len - 1)
  #  self.shrink()
  #  return (q, self)

  proc `-`*[T](self: FormalPowerSeries[T]):FormalPowerSeries[T] =
    var ret = self
    ret.applyIt(-it)
    return ret
  proc `/=`*[T](self: var FormalPowerSeries[T], v:T) = self.applyIt(it / v)
  #}}}

  proc rev*[T](self: FormalPowerSeries[T], deg = -1):auto =
    result = self
    if deg != -1: result.setlen(deg)
    result.reverse
  
  proc pre*[T](self: FormalPowerSeries[T], sz:int):auto =
    result = self
    result.setlen(min(self.len, sz))
  
  proc `shr`*[T](self: FormalPowerSeries[T], sz:int):auto =
    if self.len <= sz: return initFormalPowerSeries[T](0)
    result = self
    if sz >= 1: result.delete(0, sz - 1)
  proc `shl`*[T](self: FormalPowerSeries[T], sz:int):auto =
    result = initFormalPowerSeries[T](sz)
    var tmp = result & self
    result = tmp
  
  proc diff*[T](self: FormalPowerSeries[T]):auto =
    let n = self.len
    result = initFormalPowerSeries[T](max(0, n - 1))
    for i in 1..<n:
      result[i - 1] = self[i] * T(i)
  
  proc integral*[T](self: FormalPowerSeries[T]):auto =
    let n = self.len
    result = initFormalPowerSeries[T](n + 1)
    result[0] = T(0)
    when T is StaticModInt[998244353]:
      const modulus = 998244353
      if n in 128..<(modulus):
        # Build inverses in unused output slots, then scale the coefficients.
        result[1] = T(1)
        const prime = 998244353'u32
        for i in 2..n:
          let divisor = uint32(i)
          let quotient = prime div divisor
          let remainder = prime - quotient * divisor
          result[i] = T.raw(prime - quotient) * result[int(remainder)]
        for i in 0..<n: result[i+1] *= self[i]
        return
    for i in 0..<n: result[i + 1] = self[i] / T(i + 1)
  # F(0) must not be 0
  proc directDenseTail(
      f: FormalPowerSeries[StaticModInt[998244353]],
      g: var FormalPowerSeries[StaticModInt[998244353]]) =
    type Mint = StaticModInt[998244353]
    const
      p = 998244353'u64
      blockSize = 16
    # At most 16 products of canonical representatives fit in uint64.
    static: doAssert p-1 <= (high(uint64) div blockSize) div (p-1)
    let first = g.len
    let invConstant = g[0]
    g.setLen(f.len)
    for k in first..<f.len:
      var reduced = 0'u64
      var i = 1
      while i + blockSize - 1 <= k:
        var batch = 0'u64
        for j in 0..<blockSize:
          batch += uint64(f[i+j].val) * uint64(g[k-i-j].val)
        reduced += batch mod p
        if reduced >= p: reduced -= p
        i += blockSize
      var batch = reduced
      for j in i..k:
        batch += uint64(f[j].val) * uint64(g[k-j].val)
      g[k] = -Mint.raw(uint32(batch mod p)) * invConstant

  proc inv*[T](self: FormalPowerSeries[T], deg = -1):auto =
    assert(not EQUAL(self[0], T(0)))
    deg.revise(self.len)
#    type F = T.get_fft_type()
#    when T is ModInt:
    when true:
      proc invFast[T](self: FormalPowerSeries[T]):auto =
#        assert(self[0] != T(0))
        let n = self.len
        var res = initFormalPowerSeries[T](1)
        res[0] = T(1) / self[0]
        var d = 1
        when T is StaticModInt[998244353]:
          # Use a short direct recurrence only when it can replace full Newton stages.
          let seedLength =
            if n >= 128: 64
            elif n >= 64: 32
            elif n >= 32: 16
            elif n >= 16: 8
            else: 1
          if seedLength > 1:
            let invConstant = res[0]
            res.setLen(seedLength)
            for k in 1..<seedLength:
              var coefficient = T(0)
              for i in 1..k:
                coefficient += self[i] * res[k-i]
              res[k] = -coefficient * invConstant
            d = seedLength
        while d < n:
          when T is StaticModInt[998244353] and not defined(nacl011LegacyFpsTail):
            if d >= 4096 and n-d in 9..16:
              directDenseTail(self,res)
              return res
            # For a short final block, the already known coefficients suffice.
            # Each new coefficient uses only previous coefficients of the inverse.
            if d >= 256 and n - d <= 8:
              let invConstant = res[0]
              res.setLen(n)
              for k in d..<n:
                var total = T(0)
                for i in 1..k:
                  total += self[i] * res[k-i]
                res[k] = -total * invConstant
              return res
          var f, g = initFormalPowerSeries[T](2 * d)
          for j in 0..<min(n, 2 * d): f[j] = self[j]
          for j in 0..<d: g[j] = res[j]
          var
            fftf = fft(f)
            fftg = fft(g)
          f = ifft(dot(fftf, fftg, T), T)
          when T is StaticModInt[998244353] and not defined(nacl011LegacyFpsTail):
            let extra = n-d
            let limit = if d >= 8192: 512 else: 256
            if d >= 4096 and extra in 17..limit:
              # Cyclic wraparound affects only indices below d. Correct the
              # requested upper coefficients using the old reciprocal prefix.
              res.setLen(n)
              for k in 0..<extra:
                var correction = T(0)
                for j in 0..k:
                  correction += f[d+j]*res[k-j]
                res[d+k] = -correction
              return res
          for j in 0..<d:
            f[j] = T(0)
            f[j + d] = -f[j + d]
          fftf = fft(f)
          f = ifft(dot(fftf, fftg, T), T)
          f[0..<d] = res[0..<d]
          res = f
          d = d shl 1
        return res.pre(n)
      var ret = self
      ret.setlen(deg)
      return ret.invFast()
    else:
      var ret = initFormalPowerSeries[T](1)
      ret[0] = T(1) / self[0]
      var i = 1
      while i < deg:
        ret = (ret + ret - ret * ret * self.pre(i shl 1)).pre(i shl 1)
        i = i shl 1
      return ret.pre(deg)
  proc `/=`*[T](self: var FormalPowerSeries[T], r: FormalPowerSeries[T]) =
    when T.hasFFT():
      self *= r.inv()
    else:
      static:
        echo("Warning: div is slow, please write import atcoder/extra/math/ntt")
      var quotient = self.divNaive(r)
      self = move(quotient)

  proc `div=`*[T](self: var FormalPowerSeries[T], r: FormalPowerSeries[T]) =
    if self.len < r.len:
      self.resize(0)
    else:
      let n = self.len - r.len + 1
      #self = (self.rev().pre(n) * r.rev().inv(n)).pre(n).rev(n)
      var u = (self.rev().pre(n) * r.rev().inv(n)).pre(n).rev(n)
      self = u.move

# operators +, -, *, div, mod {{{
  macro declareFormalPowerSeriesOperators(op, op_eq) =
    result = quote do:
      proc `op`*[T](self:FormalPowerSeries[T];r:FormalPowerSeries[T] or T):FormalPowerSeries[T] = result = self;`op_eq`(result, r)
      proc `op`*[T](self: not FormalPowerSeries and not Monomial, r:FormalPowerSeries[T]):FormalPowerSeries[T] = result = initFormalPowerSeries[T](@[T(self)]);`op_eq`(result, r)

  declareFormalPowerSeriesOperators(`+`, `+=`)
  declareFormalPowerSeriesOperators(`-`, `-=`)
  declareFormalPowerSeriesOperators(`*`, `*=`)
  declareFormalPowerSeriesOperators(`/`, `/=`)
  
  proc `div`*[T](self, r:FormalPowerSeries[T]):FormalPowerSeries[T] = result = self;result.`div=` (r)
  proc `mod`*[T](self, r:FormalPowerSeries[T]):FormalPowerSeries[T] = result = self;result.`mod=` (r)
  # }}}
  
  # F(0) must be 1
  proc log*[T](self:FormalPowerSeries[T], deg = -1):auto =
    assert EQUAL(self[0], T(1))
    deg.revise(self.len)
    proc logProduct(f: FormalPowerSeries[T]; length: int): FormalPowerSeries[T] =
      (f.diff() * f.inv(length)).pre(length - 1).integral()
    when T is StaticModInt[998244353]:
      if deg in 4097..998244353 and self.len >= deg:
        let prefix = 1 shl fastLog2(deg - 1)
        if deg - prefix <= 64:
          var answer = logProduct(self.pre(prefix), prefix)
          answer.setLen(deg)
          var derivative = newSeq[T](deg)
          for i in 1..<prefix:
            derivative[i] = answer[i] * T.init(i)
          for k in prefix..<deg:
            var total = T(0)
            var i = 1
            while i < k:
              let stop = min(i + 16, k)
              var subtotal = 0'u64
              while i < stop:
                subtotal += derivative[i].val.uint64 * self[k-i].val.uint64
                inc i
              total += T.raw(uint32(subtotal mod 998244353'u64))
            # self[0] is one, and k is below the characteristic.
            derivative[k] = T.init(k) * self[k] - total
            answer[k] = derivative[k] / T.init(k)
          return answer
    return logProduct(self, deg)

  proc expFast[T:FieldElem](self: FormalPowerSeries[T], deg:int):auto =
    deg.revise(self.len)
    assert EQUAL(self[0], T(0))

    var inv = newSeqOfCap[T](deg + 1)
    inv.add(T(0))
    inv.add(T(1))

    proc inplace_integral(F:var FormalPowerSeries[T]) =
      let
        n = F.len
      when T is FiniteFieldElem:
        let
          M = T.mod
      while inv.len <= n:
        let i = inv.len
        when T is FiniteFieldElem:
          inv.add((-inv[M mod i]) * (M div i))
        else:
          inv.add(T(1)/T(i))
      # Nim 1.6 ORC may destroy F before evaluating a self-referential assignment.
      var shifted = @[T(0)] & F
      F = move(shifted)
      for i in 1..n: F[i] *= inv[i]

    proc inplace_diff(F:var FormalPowerSeries[T]):auto =
      if F.len == 0: return
      var tail = F[1..<F.len]
      F = move(tail)
      var coeff = T(1)
      let one = T(1)
      for i in 0..<F.len:
        F[i] *= coeff
        coeff += one
    mixin fft, ifft, dot
    type FFTType = fft(initFormalPowerSeries[T](0)).type
    mixin inplace_partial_dot
    var
      b = @[T(1), if 1 < self.len: self[1] else: T(0)]
      c = @[T(1)]
      z1f:FFTType
      z2 = @[T(1), T(0)]
      z2f = z2.fft
    var m = 2
    while m < deg:
      when T is StaticModInt[998244353]:
        let extra = deg-m
        if m >= 2048 and extra <= 32 and deg <= 998244353:
          # g'=f'g. Here each new coefficient index lies strictly below p.
          var weighted = newSeq[T](deg)
          for i in 1..<deg: weighted[i] = self[i]*T.init(i)
          b.setLen(deg)
          const p = 998244353'u64
          # The final partial block has at most 15 products plus a residue.
          static: doAssert p-1 <= (high(uint64) div 16) div (p-1)
          for k in m..<deg:
            var sum = 0'u64
            var i = 1
            while i+15 <= k:
              var blockSum = 0'u64
              for j in 0..<16:
                blockSum += uint64(weighted[i+j].val)*uint64(b[k-i-j].val)
              sum += blockSum mod p
              if sum >= p: sum -= p
              i += 16
            for j in i..k:
              sum += uint64(weighted[j].val)*uint64(b[k-j].val)
            b[k] = T.raw(uint32(sum mod p)) / T.init(k)
          return b
      var y = b
      y.resize(2 * m)
      var yf = y.fft
      z1f = z2f
      var zf = yf
      zf.setLen(m)
      inplace_partial_dot(zf, z1f, 0..<m, T)
      var z = zf.ifft(T)
      for i in 0..<m div 2: z[i] = T(0)
      zf = z.fft
      z = ifft(dot(zf, z1f, T), T)
      for i in 0..<m:z[i] *= -1
      c = c & z[m div 2..^1]
      z2 = c
      z2.resize(2 * m)
      z2f = z2.fft
      var x = self[0..<min(self.len, m)]
      inplace_diff(x)
      x.add(T(0))
      var xf = x.fft
      inplace_partial_dot(xf, yf, 0..<m, T)
      x = xf.ifft(T)
      x -= b.diff()
      x.resize(2 * m)
      for i in 0..<m - 1: x[m + i] = x[i]; x[i] = T(0)
      xf = x.fft
      inplace_partial_dot(xf, z2f, 0..<2*m, T)
      x = xf.ifft(T)
      discard x.pop()
      inplace_integral(x)
      for i in m..<min(self.len, 2 * m): x[i] += self[i]
      for i in 0..<m: x[i] = T(0)
      xf = x.fft
      inplace_partial_dot(xf, yf, 0..<2*m, T)
      x = xf.ifft(T)
      b = b & x[m..^1]
      m *= 2
    return b[0..<deg]

#   F(0) must be 0
  proc exp*[T](self: FormalPowerSeries[T], deg = -1):auto =
    assert EQUAL(self[0], T(0))
    deg.revise(self.len)

    when T is FiniteFieldElem:
      var self = self
      self.resize(deg)
      return self.expFast(deg)
    else:
      var
        ret = initFormalPowerSeries[T](@[T(1)])
        i = 1
      while i < deg:
        ret = (ret * (self.pre(i shl 1) + T(1) - ret.log(i shl 1))).pre(i shl 1)
        i = i shl 1
      return ret.pre(deg)

  proc pow*[T:FieldElem](self: FormalPowerSeries[T], k:int, deg = -1):FormalPowerSeries[T] =
    mixin pow, init
    var self = self
    deg.revise(self.len)
    if k == 0:
      result = initFormalPowerSeries[T](deg)
      result[0] = T(1)
      return
    when T is StaticModInt[998244353]:
      if k > 0 and deg in 4097..998244353 and self.len >= deg and self[0] != T(0):
        let prefix = 1 shl fastLog2(deg - 1)
        if deg - prefix <= 64:
          var answer = self.pre(prefix).pow(k, prefix)
          answer.setLen(deg)
          var weighted = newSeq[T](deg)
          let exponentScale = T.init(k) + T(1)
          for j in 1..<deg:
            weighted[j] = T.init(j) * exponentScale * self[j]
          let reciprocal = self[0].inv()
          for i in prefix..<deg:
            var total, weightedTotal = T(0)
            var j = 1
            while j <= i:
              let stop = min(j + 15, i)
              var subtotal, weightedSubtotal = 0'u64
              while j <= stop:
                let value = answer[i-j].val.uint64
                subtotal += self[j].val.uint64 * value
                weightedSubtotal += weighted[j].val.uint64 * value
                inc j
              total += T.raw(uint32(subtotal mod 998244353'u64))
              weightedTotal += T.raw(uint32(weightedSubtotal mod 998244353'u64))
            let degree = T.init(i)
            # f*g' = k*f'*g, with a unit constant term and i < modulus.
            answer[i] = (weightedTotal / degree - total) * reciprocal
          return answer
    self.resize(deg)
    for i in 0..<deg:
      if not EQUAL(self[i], T(0)):
        let rev = T(1) / self[i]
        result = (((self * rev) shr i).log(deg) * T.init(k)).exp() * (self[i].pow(k))
        #if i * k > deg:
        var p:int
        if i == 0: p = 0
        elif k > deg: p = deg + 1
        else: p = i * k
        if p > deg:
          return initFormalPowerSeries[T](deg)
        var tmp = (result shl (i * k)).pre(deg)
        result = tmp
        if result.len < deg: result.resize(deg)
        return
    return self

  proc eval*[T](self: FormalPowerSeries[T], x:T):T =
    var
      (r, w) = (T(0), T(1))
    for v in self:
      r += w * v
      w *= x
    return r

  {.push experimental: "callOperator".}
  template `()`*[T](self: FormalPowerSeries[T], x:T):T = self.eval(x)
  ##proc `()`*[T](self: FormalPowerSeries[T], x:T):T = self.eval(x)
  {.pop.}

  proc powMod*[T](self: FormalPowerSeries[T], n:int, M:FormalPowerSeries[T]):auto =
    assert not EQUAL(M[^1], T(0))
    let modinv = M.rev().inv()
    proc getDiv(base:FormalPowerSeries[T]):FormalPowerSeries[T] =
      var base = base
      if base.len < M.len:
        base.setlen(0)
        return base
      let n = base.len - M.len + 1
      return (base.rev().pre(n) * modinv.pre(n)).pre(n).rev(n)
    var
      n = n
      x = self
    result = initFormalPowerSeries[T](M.len - 1)
    result[0] = T(1)
    while n > 0:
      if (n and 1) > 0:
        var tmp = result * x
        tmp -= getDiv(tmp) * M
        result = tmp.pre(M.len - 1)
      x *= x
      x -= getDiv(x) * M
      x = x.pre(M.len - 1)
      n = n shr 1
  proc gcdImpl*[T](a, b:FormalPowerSeries[T]):FormalPowerSeries[T] =
    if a.len < b.len: return gcdImpl(b, a)
    if b.len == 0: return a
    let r = a mod b
    #echo a.len, " ", b.len, " ", r.len
    return gcdImpl(b, r)
  proc gcd*[T](a, b:FormalPowerSeries[T]):FormalPowerSeries[T] =
    var (a, b) = (a, b)
    a.shrink
    b.shrink
    return gcdImpl(a, b)
