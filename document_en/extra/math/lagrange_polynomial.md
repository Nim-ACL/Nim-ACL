# Interpolation at consecutive integer points

`lagrange_polynomial(y,t)` evaluates the unique polynomial of degree at most N from values at 0,1,...,N, where N=y.len-1. It neither accepts arbitrary x coordinates nor returns the coefficient sequence.

Supply nonempty y and a nonnegative integer t. When 0≤t≤N it returns y[t] directly. The coefficient type must support the inverse-factorial API from [combination](combination.html). For prime modulus p require N<p and invertible denominators. Composite moduli or interpolation points colliding modulo p are not generally supported.

After cache preparation the cost is O(N) time and O(N) prefix/suffix storage. Include first-use inverse-factorial growth when budgeting. Use polynomial interpolation/subproduct trees for arbitrary points and Horner evaluation for known coefficients.

## Minimal example

```nim
import atcoder/modint
import atcoder/extra/math/lagrange_polynomial
type Mint = modint998244353
let y = @[Mint(0), Mint(1), Mint(4), Mint(9)]
doAssert lagrange_polynomial(y, 10) == 100
doAssert lagrange_polynomial(y, 2) == 4
```
