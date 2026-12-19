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

A constant polynomial repeats its coefficient. For N=1, the result is the Horner evaluation at A. These cases use no inverse. In the remaining nonzero-ratio path, W must be invertible and the coefficient type, modulus and transform length must support the required [convolution](../../convolution.html). For M coefficients, preparation uses O(M+N) work and one convolution of lengths M and M+N. For evaluation points that do not follow a geometric progression, see [multipoint evaluation](multipoint_evaluation.html).

A separate regression with 61 coefficients and one evaluation point covers the Nim 1.6.20 ORC assignment-order fix in FPS multiplication. For a nonzero ratio that is not a unit of the coefficient ring, evaluate the points explicitly with Horner’s method if the inputs allow it. For degree D and M points, this takes O((D+1)M). The fast API raises ValueError for nonunit Modint ratios. With QF over Modint it checks that the norm a²−d·b² is a unit modulo the base modulus. The convolution provider determines the supported transform length. If it uses a power-of-two NTT, it needs the next power of two at or above 2M+N−1, where M is the number of coefficients. This change does not add a uniform capacity diagnostic across providers.

The fast path rejects an unrepresentable convolution length with `ValueError` before allocating its work buffers. Transform capacity and coefficient-ring requirements come from the selected provider. For general evaluation, call [polynomial.eval](polynomial.html) explicitly at each point.

The built-in direct QF provider reports an unsupported static modulus or a transform length above its root capacity. A caller can opt into the existing split provider for Modint-based QF. It uses naive multiplication for small operands and selects a direct NTT or CRT for larger operands.
