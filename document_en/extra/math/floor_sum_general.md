# Power sums of floor functions (legacy)

Legacy sums of powers of x times powers of a floor function.

## Compile-failure reproducer

> **Known library failure** The v0.5.3 check failed with Nim 1.6.20, 2.2.4, 2.2.10.

```nim
import atcoder/extra/math/floor_sum_general

let counts = floor_sum_of_linear_polynomial[int, 0, 1, int](0..3, 2, 1, 3)
doAssert counts[0][1] == 4
```

## Contract and alternatives

`floor_sum_of_linear_polynomial` is designed to sum `x^i floor((ax+b)/m)^j` over a range for each i,j. It assumes positive m and representable intermediate ax+b. The source uses Euclidean-style reduction and monoid exponentiation. The standalone example above passed with Nim 1.6.20, 2.2.4, and 2.2.10. For the ordinary sum of floor values, use [floor_sum](../../math.html).

floor_sum_of_linear_polynomial sums x^i floor((ax+b)/m)^j over a closed interval. Use positive m and types that represent the interval length, formula intermediates, and all requested moments. A single-point interval at the signed upper endpoint is supported when those results fit. The Nim 1.6.20 ORC issue in the previously reproduced mixed workload remains. For an ordinary floor sum use [floor_sum](../../math.html).

For dynamic modint from `atcoder/modint`, Pascal coefficients are rebuilt after a modulus change. Values calculated under a previous modulus must be discarded before using the new modulus.
