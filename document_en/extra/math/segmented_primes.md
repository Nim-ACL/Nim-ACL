# Interval prime enumeration

`segmentedPrimes(lower, upper)` lists primes in ascending order in an inclusive interval. The lower endpoint is nonnegative and the upper endpoint is at most high(int32). A reversed interval is empty.

The iterator reuses the growing sieve to obtain base primes through the square root of the upper endpoint. It marks each odd prime's odd multiples, starting no earlier than its square. The interval bitmap uses one bit per odd candidate. Use the existing prime-divisor table for repeated divisor lookups.
