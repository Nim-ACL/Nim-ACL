# Two-phase simplex for linear programming (coefficient requirements)

`twoStageSimplex(A, b, c)` is designed to minimize `c·x` under `A x = b` with nonnegative variables. It returns a status, objective and assignment.

## Compile-failure reproducer

> **Historical check.** The v0.5.3 example failed to compile on Nim 1.6.20, 2.2.4 and 2.2.10. The example below supplies the coefficient hooks required by the existing API.

```nim
import atcoder/extra/math/simplex

proc getEps(T: typedesc[float64]): float64 = 1e-9
proc clone(x: float64): float64 = x

let answer = twoStageSimplex(@[@[1.0]], @[3.0], @[2.0])
doAssert answer.status == OPTIMAL
doAssert abs(answer.v - 6.0) < 1e-8
doAssert answer.x == @[3.0]
```

## Contract and alternatives

Use a rectangular A with at least one row. Match b to its rows and c to its columns. The tableau uses O(N(M+N)) space and runtime depends on the pivot count. The coefficient type needs arithmetic, `getEps` and `clone`. Calling with plain float64 requires the hooks shown above.

This change resolves the missing import for a diagnostic helper. Existing numerical failures remain: Phase I can retain artificial variables on redundant or ill-conditioned constraints, and some boundary inputs return a false `OPTIMAL`. For those problems, verify feasibility and optimality independently before using the result. The example only verifies a simple, well-conditioned equality. Formal performance is unmeasured. [Release limitations](../../guide/development_status.html)

## Exactly zero rows

For an input equality A x = b, an exactly zero coefficient row with a nonzero right-hand side is infeasible. This check excludes EPS-based near zeros, rows produced by tableau updates and inequalities without their slack variable. Existing Phase I, false OPTIMAL and numerical stability issues remain. Formal performance is unmeasured.

```nim
import atcoder/extra/math/simplex
proc getEps(T: typedesc[float64]): float64 = 1e-9
proc clone(x: float64): float64 = x

for rhs in [1.0 / 35184372088832.0, -1.0 / 35184372088832.0]:
  let impossible = twoStageSimplex(@[@[0.0], @[1.0]], @[rhs, 2.0], @[3.0])
  doAssert impossible.status == NOSOLUTION
```

### Leaving-row ratio test

The ratio test compares constraint rows with a positive pivot coefficient above the tolerance. It excludes the Phase II objective during Phase I and includes the last constraint during Phase II. Ratios within the tolerance are compared by their basic-variable indices. For example, minimizing `-x + y` with `0 ≤ x ≤ 1`, `0 ≤ y ≤ 5` and `-4y ≤ 3` gives `x = 1`, `y = 0` and objective `-1`.

The use of a tolerance still limits guarantees near degeneracy. Existing problems with Phase I, artificial-variable removal, redundant constraints, false `OPTIMAL` and numerical stability remain. Formal performance is unmeasured.
