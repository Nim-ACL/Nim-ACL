# Factoring larger integers

Use fixed-base Miller–Rabin primality tests and Pollard's rho factorization of positive integers. Prefer an [Eratosthenes sieve](eratosthenes.html) for many queries within a small known bound.

## Minimal example

The implementation uses C++ `__int128` for modular multiplication; compile with a supporting C++ backend.

```nim
import atcoder/extra/math/factorization
let n = 360
let factors = factor(n)
var recovered = 1
for (prime, exponent) in factors:
  doAssert prime >= 2 and isPrime(prime) and exponent > 0
  for j in 0..<exponent: recovered *= prime
doAssert recovered == n
doAssert factor(1).len == 0
doAssert isPrime(2) and not isPrime(4)
let small = 1
doAssert not (small >= 2 and isPrime(small))
```

## Recommended API and domain

`factor(n:int):seq[(int,int)]` returns (prime,positive exponent) pairs. Factorization of one is an empty sequence. Zero and negative integers are outside the domain; check n>=1 at the call site. The implementation uses Table, so output order is unspecified. Sort the result if ordered presentation is required.

`isPrime(n:int):bool` is the primality predicate. **The current implementation still incorrectly returns true for isPrime(1).** Check `n >= 2 and isPrime(n)` at the call site. The factor(1) example uses a separate early return and does not establish that this predicate defect is fixed. No implementation repair is integrated here.

## Types, overflow and implementation constraints

The coefficient type is int, without a generic arbitrary-precision interface. Primality uses four bases for n<=10^9 and twelve for larger n. Rho also computes additions after modular multiplication and `y-x+n`; those intermediates must fit int. A sufficient bound for nonnegative intermediates is `1 <= n <= int.high div 2` for factorization, together with the required runtime and memory budget.

Do not infer ordinary-C or JavaScript support from this C++ extension. The independent C-Modint candidate does not remove this module's separate C++ dependency.

## Cost and alternatives

Primality testing with a fixed number of bases uses O(log n) modular multiplications. Rho's work depends on the factors and iteration count. This implementation tries c deterministically from one; its public contract does not provide a fixed runtime, speedup or certified tight worst-case bound. Factor recursion and tables also consume space.

Precompute smallest prime factors for repeated small-range queries. Prefer trial division or [divisor utilities](divisor.html) where that is already sufficient. Benchmark large primes/semiprimes on the actual input domain separately.

## Verification and remaining defect

The minimal example targets Nim 1.6.20/2.2.4/2.2.10, C++/refc/checked. A failing standalone isPrime(1) probe is retained separately from the successful example and is not relabeled as a repaired implementation. These checks are not a proof over the entire int domain or runtime certification of every factorization input.
