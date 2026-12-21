when not declared ATCODER_EXTRA_MATH_FLOOR_QUOTIENT_RANGES_HPP:
  const ATCODER_EXTRA_MATH_FLOOR_QUOTIENT_RANGES_HPP* = 1

  iterator floorQuotientRanges*[T: SomeInteger](
    n: T
  ): tuple[first, last, quotient: T] =
    ## Yields maximal inclusive intervals of positive divisors with the same floor(n / divisor).
    ## The intervals partition 1..n in increasing order. Requires n >= 0.
    doAssert n >= T(0)
    var first = T(1)
    while first <= n:
      let quotient = n div first
      let last = n div quotient
      yield (first, last, quotient)
      if last == n:
        break
      first = last + T(1)
