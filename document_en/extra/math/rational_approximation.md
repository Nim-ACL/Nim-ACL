# Bounded rational approximation

Use Stern–Brocot search to return lower and upper rational approximations with bounded numerator and denominator.

## Minimal example

```nim
import atcoder/extra/math/rational_approximation
doAssert rational_approximation(5, 7, 3) == ((2, 1), (5, 2))
doAssert rational_approximation(10, 7, 5) == ((7, 5), (7, 5))
doAssert rational_approximation(5, 0, 3) == ((0, 1), (0, 1))
doAssert rational_approximation(5, 1, 0) == ((1, 0), (1, 0))
```

## Recommended API

`rational_approximation(N,num,den)` returns `((p,q),(r,s))`, with p/q<=num/den<=r/s and tight bounded lower/upper candidates. It returns fraction pairs, not a rational-number class.

## Preconditions and limitations

Require N>=1, nonnegative num/den, and at least one of num/den positive, using integer arithmetic. Zero returns 0/1 at both ends; positive infinity returns 1/0. An absent finite upper candidate also uses1/0 as a sentinel. Do not perform ordinary division on that sentinel.

## Complexity and choosing an alternative

Euclidean/continued-fraction iterations use O(log(num+den+1)) arithmetic operations and O(1) extra space. This is not rounding for negative/NaN floating inputs. Use binary_search for a general monotone predicate.

[Convolution/FPS/recurrence guide](../../guide/polynomials.html) · [Verification-problem mapping](../../guide/library_checker_coverage.html)
