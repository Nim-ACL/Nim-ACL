import std/random
import atcoder/extra/math/[eratosthenes, segmented_primes]
import atcoder/extra/math/static_eratosthenes

proc prime(n:int): bool =
  if n < 2: return false
  var d = 2
  while d <= n div d:
    if n mod d == 0: return false
    inc d
  true

var dynamic = eratosthenes.initEratosthenes(2)
var fixed = static_eratosthenes.initEratosthenes(4096)
for n in 0..4096:
  let expected = prime(n)
  doAssert dynamic.isPrime(n) == expected
  doAssert fixed.isPrime(n) == expected
  if n >= 2:
    let divisor = dynamic.primeDivisor(n)
    doAssert prime(divisor) and n mod divisor == 0
    let fixedDivisor = fixed.primeDivisor(n)
    doAssert prime(fixedDivisor) and n mod fixedDivisor == 0
var rng = initRand(3314)
for trial in 0..<300:
  let lo = if trial < 3: trial
           elif trial < 285: rng.rand(25000)
           else: rng.rand(int(high(int32))-4096..int(high(int32))-256)
  let hi = lo + rng.rand(-1..250)
  var expected, actual: seq[int]
  for n in lo..hi:
    if prime(n): expected.add(n)
  for n in segmentedPrimes(lo,hi): actual.add(n)
  doAssert actual == expected, $(lo,hi)
var count = 0
for p in segmentedPrimes(0,1_000_000): inc count
doAssert count == 78_498
