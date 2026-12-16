# Polynomial evaluation at geometric points (Chirp Z)

> A standalone import can fail on v0.5.3. The import was fixed in [81e8f9c4](https://github.com/Nim-ACL/Nim-ACL/commit/81e8f9c477d4f0455ade439fd51d9d7fa9ac3af4).

Given a polynomial f, first point A, and ratio W, evaluate f(A), f(AW), …, f(AW^(N−1)) in that order.

## Minimal example

```nim
import std/algorithm
import atcoder/extra/math/[fps, chirp_z]

type Mint = modint998244353
let f = initFormalPowerSeries[Mint](@[1, 1, 1])
# f(2), f(6), f(18)
doAssert ChirpZ(f, Mint(3), 3, Mint(2)) ==
  initFormalPowerSeries[Mint](@[7, 43, 343])
doAssert ChirpZ(f, Mint(0), 3, Mint(2)) ==
  initFormalPowerSeries[Mint](@[7, 1, 1])
doAssert f == initFormalPowerSeries[Mint](@[1, 1, 1])
```

## Usage and requirements

`ChirpZ(f, W, N, A)` returns N values. Omitting A selects A=1. Omit N or pass −1 to use the length of f. Otherwise N must be nonnegative. N=0 returns an empty sequence, and an empty coefficient sequence gives N zeros. With W=0, the first point is A and the remaining points are zero.

For W≠0, W must be invertible and the coefficient type, modulus and transform length must support the required [convolution](../../convolution.html). For M coefficients, preparation uses O(M+N) work and one convolution of lengths M and M+N. For evaluation points that do not follow a geometric progression, see [multipoint evaluation](multipoint_evaluation.html).

A separate regression with 61 coefficients and one evaluation point covers the Nim 1.6.20 ORC assignment-order fix in FPS multiplication. For a nonzero ratio that is not a unit of the coefficient ring, evaluate the points explicitly with Horner’s method if the inputs allow it. For degree D and M points, this takes O((D+1)M). The fast API requires a unit ratio and sufficient transform capacity.
