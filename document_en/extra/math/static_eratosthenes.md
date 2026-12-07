# Static Eratosthenes

## Purpose

Build a fixed prime-divisor table up to a compile-time bound N. The bound is
static; ordinary initialization still performs the sieve at runtime.

## Example

```nim
import atcoder/extra/math/static_eratosthenes
var sieve = initEratosthenes(128)
doAssert sieve.isPrime(127)
doAssert not sieve.isPrime(1)
doAssert sieve.factor(1).len == 0
doAssert sieve.divisor(12) == @[1, 2, 3, 4, 6, 12]
```

## APIs

| API | Meaning |
|---|---|
| `initEratosthenes(N)` | Construct with static N and infer the returned type |
| `sieve.init()` | Reinitialize the existing bound |
| `sieve.isPrime(n)` | Primality for 0<=n<=N; false for zero and one |
| `sieve.primeDivisor(n)` | One prime divisor for 2<=n<=N; not necessarily the smallest |
| `sieve.factor(n)` | Prime/exponent pairs for 1<=n<=N; empty for one |
| `sieve.divisor(n)` | Sorted positive divisors for 1<=n<=N |

## Contracts

N is a nonnegative compile-time constant. The table is `array[N+1,int32]`,
including N. Table entries, indices and p*p intermediates must be representable
and storage must fit the environment. Mutating public pdiv breaks invariants.
Factorization of zero is not a defined mathematical operation of this API.

Construction takes O(N log log N) time and O(N) table storage. After construction,
primality and prime-divisor lookups take O(1); factorization takes at most
O(log n) divisions. Generating tau divisors additionally sorts them in
O(tau log tau) time. factor/divisor require a var receiver.

This value object contains a fixed array. Large-object assignments can require
substantial storage/copies, depending on compiler elision and the use site.
No speed advantage over the dynamic version has been certified.

## Validation and alternatives

Use [dynamic Eratosthenes](eratosthenes.html) for growth, indexed-prime queries
or prime iteration. This fixed version has no getPrime or enumPrime. The two
modules share a factory name; qualify it when importing both, as shown in the
[number theory guide](../../guide/number_theory.html).

`tests/documentation/sieve_selection.nim` checks bound 128 against the dynamic
version and independent trial factor/divisor arithmetic.
