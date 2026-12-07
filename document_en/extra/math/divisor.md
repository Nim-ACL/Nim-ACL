# Divisors and trial factorization

Enumerate positive divisors or prime/exponent pairs. Trial-division inputs must satisfy n≥1.

- `divisor(n)` returns divisors in ascending order; `divisor(1)==@[1]`.
- `prime_factorization(n)` returns ascending `(p,e)` pairs. The factorization of one is empty.
- `divisor(f: openArray[(p,e)])` takes distinct primes with nonnegative exponents; all generated products must fit int.
- `divisor(primes: openArray[int])` takes repeated prime factors, such as 2,2,3 for 12, and sorts them internally. An empty factorization produces only divisor one.

Trial division uses O(sqrt(n)) divisions. Sorting D divisors adds O(D log D). Generating from K factor pairs takes roughly O(K+D log D) time and O(D) space; repeated-prime input also needs its input sort. Current loop conditions use i*i or p*p, so these intermediates must fit too. Overflow safety for every input near int.high is not guaranteed.

Use a dynamic/static prime sieve for many small factorizations, or [factorization](factorization.html) when trial division is too expensive.

## Minimal example

```nim
import atcoder/extra/math/divisor
let factors = prime_factorization(12)
doAssert factors == @[(p: 2, e: 2), (p: 3, e: 1)]
doAssert divisor(12) == @[1, 2, 3, 4, 6, 12]
doAssert divisor(factors) == divisor(12)
doAssert divisor(@[2, 2, 3]) == divisor(12)
doAssert prime_factorization(1).len == 0
```
