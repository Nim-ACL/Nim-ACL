when not declared ATCODER_FORMAL_POWER_SERIES_SQRT:
  const ATCODER_FORMAL_POWER_SERIES_SQRT* = 1
  import atcoder/extra/math/formal_power_series
  import atcoder/extra/math/mod_sqrt
  import atcoder/modint
  import std/options

  proc sqrt*[T](self: FormalPowerSeries[T], deg = -1):Option[FormalPowerSeries[T]] =
    let n = self.len
    deg.revise(n)
    if self[0] == 0:
      for i in 1..<n:
        if self[i] != 0:
          if (i and 1) > 0: return FormalPowerSeries[T].none
          if deg - i div 2 <= 0: break
          var opt = (self shr i).sqrt(deg - i div 2)
          if not opt.isSome: return FormalPowerSeries[T].none
          var ret = opt.get shl (i div 2)
          if ret.len < deg: ret.setlen(deg)
          return ret.some
      return initFormalPowerSeries[T](deg).some
  
    var ret:FormalPowerSeries[T]
#    if self.isSetSqrt:
    let opt = modSqrt(self[0])
    if not opt.isSome: return FormalPowerSeries[T].none
    ret = initFormalPowerSeries[T](@[T(opt.get)])
  
    let inv2 = T(1) / T(2)
    var i = 1
    while i < deg:
      when T is StaticModInt[998244353]:
        if i >= 1024 and deg - i <= 64 and ret[0] != T(0):
          let invDoubleRoot = inv2 / ret[0]
          ret.setLen(deg)
          for k in i..<deg:
            # Pair the equal products at j and k-j. A block of 16
            # products of canonical residues fits in uint64.
            let stop = (k + 1) div 2
            var total = T(0)
            var j = 1
            while j < stop:
              let endBlock = min(j + 16, stop)
              var subtotal = 0'u64
              while j < endBlock:
                subtotal += ret[j].val.uint64 * ret[k - j].val.uint64
                inc j
              total += T.init(subtotal)
            total += total
            if (k and 1) == 0:
              total += ret[k div 2] * ret[k div 2]
            let coefficient = if k < n: self[k] else: T(0)
            ret[k] = (coefficient - total) * invDoubleRoot
          return ret.some
      ret = (ret + self.pre(i shl 1) * ret.inv(i shl 1)) * inv2
      i = i shl 1
    return ret.pre(deg).some
