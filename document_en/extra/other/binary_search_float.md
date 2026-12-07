# Binary search on real intervals

Approximate a monotone predicate boundary using per-type tolerances.

## Minimal example

```nim
import std/math
import atcoder/extra/other/[binary_search_float, floatutils]
proc enough(x: float): bool = x * x >= 2.0
proc feasible(x: float): bool = x * x <= 2.0
let lower = minLeft(enough, 0.0 .. 2.0)
let upper = maxRight(feasible, 0.0 .. 2.0)
doAssert abs(lower - sqrt(2.0)) < 1e-8
doAssert abs(upper - sqrt(2.0)) < 1e-8
```

## Recommended API

`minLeft(f,l..r)` returns the feasible right side of a false-to-true boundary; `maxRight` returns the feasible left side of a true-to-false boundary. minLeft returns positive INF when f(r) is false; maxRight returns negative INF when f(l) is false.

## Preconditions and limitations

Require ordered finite endpoints and the appropriate monotone predicate. Stopping uses floatutils.valid_range with no iteration cap. Intermediate l+r must remain finite, and EPS/range must permit termination before midpoint rounding stalls at an endpoint. Arbitrarily tiny positive EPS does not guarantee termination.

## Cost and alternatives

I iterations use O(I) predicate calls and O(1) working space, excluding predicate cost. EPS is shared by the Real type. Use integer binary_search for exact integer boundaries.

[Examples with existing APIs](../../guide/api_examples.html) · [Version scope](../../guide/version_compatibility.html)
