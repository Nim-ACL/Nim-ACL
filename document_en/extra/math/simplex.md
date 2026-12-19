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

Phase I uses artificial variables to find feasibility. Phase II restores the original objective on the retained constraints. When an artificial variable remains basic at zero, the solver pivots it out on a usable original nonbasic column, or removes an equality whose transformed original coefficients and right-hand side are exactly zero.

For built-in floating-point types, an arithmetic uncertainty in the preliminary solver can trigger a restricted fallback. It may remove original equalities only after exact integer elimination certifies their dependence, including the right-hand side. Power-of-two row scaling preserves the input binary values. If exact conversion or the bounded elimination cannot complete, the fallback leaves UNKNOWN. For a recovered OPTIMAL result it also checks the original primal and objective residuals, reduced-system dual feasibility, and the primal-dual objective gap. These residual checks use scaled floating-point bounds. The proof of row dependence is exact for the input binary values, while the returned numerical optimum has the usual floating-point limitations. The fallback makes at most one retry, on a strictly smaller equality system. UNKNOWN means that the solver did not establish one of its other statuses. General inequality constraints require explicit slack variables. The tested coefficient paths include float32, float64 and exact rational coefficients with the required hooks. No external numerical library is required.

If bounded integer elimination cannot represent an input row, the fallback can also recognize exact dyadic duplicate equalities. It compares the binary significands and relative exponents of the entire augmented row, including the right-hand side. The duplicate check does not round coefficients or add another solver retry.
