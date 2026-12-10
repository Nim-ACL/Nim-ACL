
when not declared ATCODER_CONVEX_HULL_TRICK_ADD_MONOTONE:
  const ATCODER_CONVEX_HULL_TRICK_ADD_MONOTONE* = 1
  import std/deques
  import atcoder/extra/numeric/int128

  type ConvexHullTrickAddMonotone*[T] = object
    isMin*: bool
    H*: Deque[(T, T)]

  proc initConvexHullTrickAddMonotone*[T](isMin: bool): ConvexHullTrickAddMonotone[T] =
    return ConvexHullTrickAddMonotone[T](H: initDeque[(T, T)](), isMin: isMin)

  proc empty*[T](self: ConvexHullTrickAddMonotone[T]): bool =
    self.H.len == 0

  proc sgn[T](self: ConvexHullTrickAddMonotone[T], x: T): int =
    return if x == T(0): 0 else: (if x < T(0): -1 else: 1)

  proc coefficient[T](self: ConvexHullTrickAddMonotone[T], value: T): auto =
    when T is SomeSignedInt:
      # In max mode, T.low encodes -T.low. No other negated coefficient
      # can take that representation, so the public deque type is retained.
      if not self.isMin and value == T.low: -toInt128(value)
      else: toInt128(value)
    else:
      value

  proc check[T](self: ConvexHullTrickAddMonotone[T], a, b, c: (T, T)): bool =
    when T is SomeSignedInt:
      # The deque orders slopes from largest to smallest. Because both
      # slope differences are nonpositive, compare the reversed inequality
      # using their unsigned magnitudes (up to 2^64-1).
      let
        dx1 = low64(self.coefficient(a[0]) - self.coefficient(b[0]))
        dx2 = low64(self.coefficient(b[0]) - self.coefficient(c[0]))
        dy1 = self.coefficient(b[1]) - self.coefficient(a[1])
        dy2 = self.coefficient(c[1]) - self.coefficient(b[1])
        left = toUInt128(dx1) * toUInt128(low64(abs(dy2)))
        right = toUInt128(dx2) * toUInt128(low64(abs(dy1)))
      let
        leftNegative = dy2 < toInt128(0)
        rightNegative = dy1 < toInt128(0)
      if leftNegative != rightNegative: return leftNegative
      if leftNegative: return left >= right
      return left <= right
    else:
      if b[1] == a[1] or c[1] == b[1]:
        return self.sgn(b[0] - a[0]) * self.sgn(c[1] - b[1]) >= self.sgn(c[0] - b[0]) * self.sgn(b[1] - a[1])

      return
        (b[0] - a[0]).float * self.sgn(c[1] - b[1]).float / abs(b[1] - a[1]).float >=
        (c[0] - b[0]).float * self.sgn(b[1] - a[1]).float / abs(c[1] - b[1]).float

  proc add*[T](self: var ConvexHullTrickAddMonotone[T], a, b: T) =
    var (a, b) = (a, b)

    if not self.isMin:
      when T is SomeSignedInt:
        if a != T.low: a = -a
        if b != T.low: b = -b
      else:
        a *= -1
        b *= -1

    let line = (a, b)

    if self.empty():
      self.H.addFirst(line)
      return

    if self.coefficient(self.H[0][0]) <= self.coefficient(a):
      if self.H[0][0] == a:
        if self.coefficient(self.H[0][1]) <= self.coefficient(b):
          return
        discard self.H.popFirst()

      while self.H.len >= 2 and self.check(line, self.H[0], self.H[1]):
        discard self.H.popFirst()

      self.H.addFirst(line)
    else:
      assert self.coefficient(a) <= self.coefficient(self.H[self.H.len - 1][0])

      if self.H[self.H.len - 1][0] == a:
        if self.coefficient(self.H[self.H.len - 1][1]) <= self.coefficient(b):
          return
        discard self.H.popLast()

      while self.H.len >= 2 and self.check(self.H[self.H.len - 2], self.H[self.H.len - 1], line):
        discard self.H.popLast()

      self.H.addLast(line)

  proc get_y[T](self: ConvexHullTrickAddMonotone[T], a: (T, T), x: T): auto =
    when T is SomeSignedInt:
      self.coefficient(a[0]) * toInt128(x) + self.coefficient(a[1])
    else:
      a[0] * x + a[1]

  proc chosenValue[T](self: ConvexHullTrickAddMonotone[T], line: (T, T), x: T): T =
    let evaluated = self.get_y(line, x)
    let value = if self.isMin: evaluated else: -evaluated
    when T is SomeSignedInt:
      if value < toInt128(T.low) or value > toInt128(T.high):
        raise newException(OverflowDefect, "ConvexHullTrick query result is out of range")
      return T(toInt(value))
    else:
      return value

  proc query*[T](self: ConvexHullTrickAddMonotone[T], x: T): T =
    assert not self.empty()

    var (l, r) = (-1, self.H.len - 1)

    while l + 1 < r:
      let m = (l + r) shr 1

      if self.get_y(self.H[m], x) >= self.get_y(self.H[m + 1], x):
        l = m
      else:
        r = m

    return self.chosenValue(self.H[r], x)

  proc query_monotone_inc*[T](self: var ConvexHullTrickAddMonotone[T], x: T): T =
    assert not self.empty()

    while self.H.len >= 2 and self.get_y(self.H[0], x) >= self.get_y(self.H[1], x):
      discard self.H.popFirst()

    return self.chosenValue(self.H[0], x)

  proc query_monotone_dec*[T](self: var ConvexHullTrickAddMonotone[T], x: T): T =
    assert not self.empty()

    while self.H.len >= 2 and self.get_y(self.H[self.H.len - 1], x) >= self.get_y(self.H[self.H.len - 2], x):
      discard self.H.popLast()

    return self.chosenValue(self.H[self.H.len - 1], x)
