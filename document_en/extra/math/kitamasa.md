# Matrix power action via its characteristic polynomial

Reduce x^k modulo the characteristic polynomial to compute A^k b. Its arguments differ from recurrence-only APIs often called Kitamasa.

## Known failure reproducer

> **Known library failure** The v0.5.3 check failed with Nim 1.6.20, 2.2.4, 2.2.10. For small recurrences, use [matrix exponentiation](matrix.html).

```nim
import atcoder/modint
import atcoder/extra/math/[ntt, formal_power_series]
type Mint = modint998244353
import atcoder/extra/math/[matrix, kitamasa]
type Mat = DynamicMatrixType(Mint)
let a = Mat.init([[1, 1], [1, 0]])
let b = Mat.initVector([1, 0])
doAssert a.kitamasa(b, 10) == Mat.initVector([89, 55])
doAssert a.kitamasa(b, 0) == b
```

This Fibonacci example fails against its expected result with Nim 2.2.10, ORC and checks enabled. For a runnable matrix-power example, see [Matrix](matrix.html).

## Recommended API

Use `A.kitamasa(b,k)` with an n×n Matrix, an n-element vector and nonnegative int k. The implementation writes a[1], so n>=2 is required; n=0/1 are not automatically handled.

## Preconditions and limitations

This reuses Matrix, characteristic polynomials and polynomial remainders; the example uses Modint. Nonzero pivots need inverses, unlike matrix multiplication over a general semiring. The input matrix/vector are preserved.

## Complexity and choosing an alternative

O(n³) for the dense characteristic polynomial and reconstruction, O(M(n) log k) for polynomial powering, and O(n²) extra space. The released `(A ^ k) * b` works under weaker algebraic requirements; choose by task without assuming a speed advantage.

[Convolution/FPS/recurrence guide](../../guide/polynomials.html) · [Verification-problem mapping](../../guide/library_checker_coverage.html)

The related reference below may have different prerequisites or a different API. [Matrix](matrix.html)
