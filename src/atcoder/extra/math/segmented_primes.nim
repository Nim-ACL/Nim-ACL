when not declared ATCODER_EXTRA_MATH_SEGMENTED_PRIMES_HPP:
  const ATCODER_EXTRA_MATH_SEGMENTED_PRIMES_HPP* = 1
  import atcoder/extra/math/eratosthenes

  iterator segmentedPrimes*(lower, upper: int): int =
    ## Lists primes in an inclusive, nonnegative interval with signed-32-bit endpoints.
    ## Represented candidates are odd and use one bit each.
    doAssert lower >= 0 and upper <= int(high(int32))
    if lower <= upper and upper >= 2:
      if lower <= 2: yield 2
      let first = int64(max(3,lower) or 1)
      if first <= int64(upper):
        let count = int((int64(upper)-first) div 2+1)
        var composite = newSeq[uint64]((count+63) div 64)
        var sieve = initEratosthenes(8)
        var i = 1
        while true:
          let p = int64(sieve.getPrime(i))
          if p > int64(upper) div p: break
          inc i
          var start = max(p*p, ((first+p-1) div p)*p)
          if (start and 1) == 0: start += p
          var digit = (start-first) div 2
          while digit < count:
            composite[int(digit) shr 6] = composite[int(digit) shr 6] or
              (1'u64 shl (int(digit) and 63))
            digit += p
        for digit in 0..<count:
          if ((composite[digit shr 6] shr (digit and 63)) and 1) == 0:
            yield int(first+2*int64(digit))
