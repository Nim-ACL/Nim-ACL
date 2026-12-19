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

The Phase I repair covers cases where a zero artificial basic variable caused a false `OPTIMAL` or incorrect unbounded status. Ill-conditioned cases can still be numerically undecidable; verify feasibility and optimality independently when needed. The example only verifies a simple, well-conditioned equality. Formal performance is unmeasured. [Release limitations](../../guide/development_status.html)

## Exactly zero rows

For an input equality A x = b, an exactly zero coefficient row with a nonzero right-hand side is infeasible. This check excludes EPS-based near zeros, rows produced by tableau updates and inequalities without their slack variable. Other ill-conditioned cases are subject to the numerical limits described below. Formal performance is unmeasured.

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

The use of a tolerance still limits guarantees near degeneracy. The Phase I repair below addresses the tested artificial-variable and redundant-row failures. Formal performance is unmeasured.

### Phase I basis and numerical status

Phase I uses artificial variables to find feasibility. Phase II restores the original objective on the retained constraints. When an artificial variable remains basic at zero, the solver pivots it out on a usable original nonbasic column when possible. With built-in floating-point coefficients, immediate removal of a zero tableau row also requires that the corresponding input equation have all-zero coefficients and right-hand side. Other ambiguous cases enter the UNKNOWN fallback.

The fallback removes original equalities only when it proves their dependence, including the right-hand side. It first tries bounded exact integer elimination. It can also recognize equivalent equalities when one entire augmented row differs from another by a common sign and a power of two. It checks the input binary significands and relative exponents without rescaling the coefficients. Inconsistent or merely near-dependent rows do not qualify as duplicates. For inequalities, encode the slack variables explicitly.

The solver retries at most once on a strictly smaller equality system. Before returning OPTIMAL after a retry, it checks the original primal and objective residuals, reduced-system dual feasibility and the primal-dual objective gap with scaled floating-point tolerances. The dependence proof applies exactly to the binary input values. The returned numerical optimum remains subject to floating-point limitations. UNKNOWN means the solver could not establish another status. The tested coefficient paths include float32, float64 and exact rational coefficients with the required hooks. No external numerical library is required. Formal performance is unmeasured.
