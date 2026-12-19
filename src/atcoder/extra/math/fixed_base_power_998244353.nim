import atcoder/modint

const
  Prime998 = 998244353'u64
  Width998 = 1 shl 15

type
  FixedBase998* = object
    low, high: seq[modint998244353]
    zeroBase: bool

proc initFixedBase998*(base: modint998244353): FixedBase998 =
  type Mint = modint998244353
  result.zeroBase = base == Mint.init(0)
  if result.zeroBase:
    result.low = @[Mint.init(1)]
    return
  result.low = newSeq[Mint](Width998)
  result.low[0] = Mint.init(1)
  for i in 1..<result.low.len:
    result.low[i] = result.low[i-1] * base
  let stride = result.low[^1] * base
  result.high = newSeq[Mint](int((Prime998-2) div Width998.uint64)+1)
  result.high[0] = Mint.init(1)
  for i in 1..<result.high.len:
    result.high[i] = result.high[i-1] * stride

proc pow*(table: FixedBase998; exponent: uint64): modint998244353 =
  type Mint = modint998244353
  if table.low.len == 0:
    raise newException(ValueError, "fixed-base table is uninitialized")
  if table.zeroBase:
    return Mint.init(ord(exponent == 0))
  let reduced = exponent mod (Prime998-1)
  table.low[int(reduced mod Width998.uint64)] * table.high[int(reduced div Width998.uint64)]

