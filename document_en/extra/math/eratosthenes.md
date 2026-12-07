# Prime Sieve (Eratosthenes)

## What it does

Reuse a growing prime-divisor table for many small-integer primality,
factorization and divisor queries.

## Minimal example

```nim
import atcoder/extra/math/eratosthenes
var es = initEratosthenes(8)
doAssert es.isPrime(101)
doAssert es.factor(1).len == 0
let p = es.primeDivisor(84)
doAssert 84 mod p == 0
doAssert es.divisor(12) == @[1, 2, 3, 4, 6, 12]
var primes: seq[int]
for p in es.enumPrime(10): primes.add(p)
doAssert primes == @[2, 3, 5, 7]
```

## Recommended APIs

| API | Contract |
|---|---|
| `initEratosthenes(n=10000)` | Prepare a table covering indices below n; exact stored length is not promised |
| `es.isPrime(n)` | n>=0; false for zero and one |
| `es.primeDivisor(n)` | One prime divisor of n>=2; not necessarily the smallest |
| `es.factor(n)` | Prime/exponent pairs for n>=1; one gives an empty sequence; do not require a particular factor order |
| `es.divisor(n)` | Sorted positive divisors of n>=1 |
| `es.getPrime(i)` / `es[i]` | The zero-based ith prime, i>=0; may grow the table |
| `es.enumPrime(P)` | Primes up to and including a finite P in increasing order; iteration can stop early |

## Preconditions and complexity

Queries take a var receiver because they can expand the table. With maximum
allocated length M, construction and geometric growth take O(M log log M)
total work and O(M) storage. A primality/divisor-table lookup is O(1) only
when no expansion is needed. Getting an already enumerated prime is O(1);
a request beyond the current table adds construction work.

Without expansion, factorization takes at most O(log n) divisions. Enumerating
divisors additionally generates and sorts the divisor list: O(tau log tau)
work for tau divisors. Prime iteration scans odd integers up to P as well as
paying any table growth; it is not an O(1)-per-prime generator.

The table stores int32 entries. Indices, doubling and p*p intermediates must
be representable and allocation must fit the environment. The table is not
a replacement for large 64-bit integer primality/factorization. Do not mutate
its public table fields to bypass these invariants.

`primeDivisor(12)` can return 3 in this implementation. Calling the table a
smallest-prime-factor table would impose a contract it does not provide.

## Alternatives and validation

`static_eratosthenes` uses a compile-time bound N and a fixed 0..N array.
Both modules have an Eratosthenes type/factory; qualify constructors when
importing both. The test `tests/documentation/sieve_selection.nim` compares
factorizations and sorted divisors of 128 positive integers with independent
trial arithmetic. It also checks selected iteration limits. This is not an
integer-width boundary certificate.

[Number theory guide](../../guide/number_theory.html) ·
[Large-integer factorization](factorization.html) ·
[AAL prime sieve](https://info.atcoder.jp/entry/algorithm_lectures/prime_sieve)
