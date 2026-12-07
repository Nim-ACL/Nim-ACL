# Two-phase simplex for linear programming (coefficient requirements)

`twoStageSimplex(A, b, c)` is designed to minimize `c·x` under `A x = b` with nonnegative variables. It returns a status, objective and assignment.

## Compile-failure reproducer

> **Known library failure** The v0.5.3 check failed with Nim 1.6.20, 2.2.4, 2.2.10.

```nim
import atcoder/extra/math/simplex

let (status, optimum, x) = twoStageSimplex(@[@[1.0]], @[3.0], @[2.0])
doAssert abs(optimum - 6.0) < 1e-8
doAssert x.len == 1 and abs(x[0] - 3.0) < 1e-8
echo status
```

## Contract and alternatives

Use a rectangular A with at least one row. Match b to its rows and c to its columns. The solver allocates a tableau including auxiliary variables, using O(N(M+N)) space. Runtime depends on pivot count. The coefficient type needs arithmetic, `getEps` and `clone`. The ordinary float64 example below fails to compile on all three tested Nim versions. A general float64 alternative in Nim-ACL has yet to be verified.

This release guide has no equivalent runnable linear-programming example. [release limitations](../../guide/development_status.html)
