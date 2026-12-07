# Power sums of floor functions (legacy)

Legacy sums of powers of x times powers of a floor function. Standalone import currently fails.

## Compile-failure reproducer

> **Known library failure** The v0.5.3 check failed with Nim 1.6.20, 2.2.4, 2.2.10.

```nim
import atcoder/extra/math/floor_sum_general

let counts = floor_sum_of_linear_polynomial[int, 0, 1, int](0..3, 2, 1, 3)
doAssert counts[0][1] == 4
```

## Contract and alternatives

`floor_sum_of_linear_polynomial` is designed to sum `x^i floor((ax+b)/m)^j` over a range for each i,j. It assumes positive m and representable intermediate ax+b. The source uses Euclidean-style reduction and monoid exponentiation. The example fails to resolve `Int128` on all three versions. For the ordinary sum of floor values, use [floor_sum](../../math.html).

The related reference below may have different prerequisites or a different API. [standard floor sum](../../math.html)
