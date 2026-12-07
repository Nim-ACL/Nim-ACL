# Primes, divisors and number theory

## Choose by task

| Task | Library | Conditions |
|---|---|---|
| Modular arithmetic and CRT | [Math](../math.html) | pow_mod / inv_mod / crt / floor_sum. |
| Factor many small integers | [Prime Factor](../extra/math/eratosthenes.html) | Check the preprocessing bound and memory requirement. |
| Primality and factorization of large integers | [Factorization](../extra/math/factorization.html) | Check the supported integer width and randomization. |
| Binomial coefficients modulo a prime | [Combination Table](../extra/math/combination_table.html) | Factorials must be invertible; use the dedicated alternative for composite moduli. |

## Preconditions and tradeoffs

Separate operations needing only addition and multiplication from those requiring inverses. A Modint type alone does not guarantee a prime modulus. Zero and nonunits are not invertible.

## Examples and detailed contracts

Follow the references above for minimal examples, type parameters and complexity.

[Library index](../index.html)

## Growing and fixed-bound sieves

```nim
import atcoder/extra/math/eratosthenes as growingSieve
import atcoder/extra/math/static_eratosthenes as fixedSieve
var dynamic = growingSieve.initEratosthenes(8)
var bounded = fixedSieve.initEratosthenes(128)
doAssert dynamic.isPrime(101) and bounded.isPrime(101)
```

The dynamic version grows its table; the static bound is a compile-time value.
A table entry is one prime divisor and need not be the smallest. Separate an
O(1) existing-table lookup from the additional growth work. The source example
`tests/documentation/sieve_selection.nim` also compares divisor/factor queries
with independent trial arithmetic.
