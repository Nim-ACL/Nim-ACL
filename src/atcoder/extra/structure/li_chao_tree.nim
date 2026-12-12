
when not declared ATCODER_LI_CHAO_TREE_HPP:
  const ATCODER_LI_CHAO_TREE_HPP* = 1
  import std/algorithm
  import std/sequtils
  import atcoder/extra/numeric/int128

  type
    Line*[T] = object
      a*, b*: T

    LiChaoTree*[T] = object
      len*: int
      xs*: seq[T]
      seg*: seq[Line[T]]

  proc initLine*[T](a, b: T): Line[T] =
    Line[T](a: a, b: b)

  proc evalLiChaoLine[T](line: Line[T], x: T): auto {.inline.} =
    when T is SomeSignedInt:
      when sizeof(T) < 8:
        int64(line.a) * int64(x) + int64(line.b)
      else:
        toInt128(line.a) * toInt128(x) + toInt128(line.b)
    elif T is SomeUnsignedInt:
      when sizeof(T) < 8:
        uint64(line.a) * uint64(x) + uint64(line.b)
      else:
        toUInt128(line.a) * toUInt128(x) + toUInt128(line.b)
    else:
      # Preserve the original get return conversion for generic numeric types.
      let value: T = line.a * x + line.b
      value

  proc narrowLiChaoValue[T, Value](_: typedesc[T], value: Value): T {.inline.} =
    when T is SomeInteger:
      when sizeof(T) == 8:
        when T is SomeSignedInt:
          if value < toInt128(low(T)) or value > toInt128(high(T)):
            raise newException(OverflowDefect, "Li Chao evaluation is outside its result type")
        else:
          if high64(value) != 0:
            raise newException(OverflowDefect, "Li Chao evaluation is outside its result type")
        cast[T](low64(value))
      else:
        if value < low(T) or value > high(T):
          raise newException(OverflowDefect, "Li Chao evaluation is outside its result type")
        T(value)
    else:
      value

  proc get*[T](self: Line[T], x: T): T =
    narrowLiChaoValue(T, evalLiChaoLine(self, x))

  proc over*[T](self, b: Line[T], x: T): bool =
    evalLiChaoLine(self, x) < evalLiChaoLine(b, x)

  proc initLiChaoTree*[T](x: seq[T], inf_val: T): LiChaoTree[T] =
    var xs = x
    xs.sort
    xs = xs.deduplicate(true)

    if xs.len == 0:
      return LiChaoTree[T](len: 0, xs: xs)

    var len = 1
    while len < xs.len:
      len = len shl 1

    while xs.len < len:
      when T is SomeInteger:
        # Repeating the last coordinate keeps the padded sequence sorted.
        if xs[^1] == high(T):
          xs.add(xs[^1])
          continue
      xs.add(xs[^1] + T(1))

    return LiChaoTree[T](
      len: len,
      xs: xs,
      seg: newSeqWith(2 * len - 1, initLine(T(0), inf_val))
    )

  proc updateLine[T](self: var LiChaoTree[T], line: Line[T], k, l, r: int) =
    var x = line
    let m = (l + r) shr 1

    let
      latte = x.over(self.seg[k], self.xs[l])
      malta = x.over(self.seg[k], self.xs[m])

    if malta:
      swap(self.seg[k], x)

    if r - l == 1:
      return

    if latte != malta:
      self.updateLine(x, 2 * k + 1, l, m)
    else:
      self.updateLine(x, 2 * k + 2, m, r)

  proc updateSegment[T](self: var LiChaoTree[T], line: Line[T], ql, qr, k, l, r: int) =
    if qr <= l or r <= ql:
      return

    if ql <= l and r <= qr:
      self.updateLine(line, k, l, r)
      return

    let m = (l + r) shr 1
    self.updateSegment(line, ql, qr, 2 * k + 1, l, m)
    self.updateSegment(line, ql, qr, 2 * k + 2, m, r)

  proc update*[T](self: var LiChaoTree[T], a, b: T, s: Slice[int]) =
    if self.len == 0: return

    let
      ql = max(0, s.a)
      qr = min(self.len - 1, s.b) + 1

    assert ql <= qr

    if ql < qr:
      self.updateSegment(initLine(a, b), ql, qr, 0, 0, self.len)

  proc update*[T](self: var LiChaoTree[T], a, b: T) =
    if self.len > 0:
      self.updateLine(initLine(a, b), 0, 0, self.len)

  proc query*[T](self: LiChaoTree[T], k: int): T =
    assert 0 <= k and k < self.len

    let x = self.xs[k]
    var k = k + self.len - 1

    var best = evalLiChaoLine(self.seg[k], x)

    while k > 0:
      k = (k - 1) shr 1
      let candidate = evalLiChaoLine(self.seg[k], x)
      when T is SomeInteger:
        if candidate < best:
          best = candidate
      else:
        best = min(best, candidate)

    result = narrowLiChaoValue(T, best)
