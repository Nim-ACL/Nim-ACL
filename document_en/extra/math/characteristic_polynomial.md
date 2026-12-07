# Characteristic polynomial

For a square matrix A, compute the coefficients of det(xI − A) in ascending degree. The example obtains x² − 5x − 2.

## Minimal example

```nim
import atcoder/modint
import atcoder/extra/math/[matrix, characteristic_polynomial]

type Mint = modint998244353
type M = DynamicMatrixType(Mint)
let a = M.init([[1, 2], [3, 4]])
doAssert a.characteristicPolynomial() == @[Mint(-2), Mint(-5), Mint(1)]
```

## API and requirements

`characteristicPolynomial(A)` accepts an N×N static or dynamic matrix and returns N+1 coefficients, with leading coefficient 1. The 0×0 case returns the constant polynomial 1. The input matrix stays intact.

The algorithm inverts nonzero pivots, so use field coefficients. A prime-modulus Modint gives exact coefficients in that field. General integer matrices and arbitrary composite moduli do not supply the required inverses.

Copying the matrix, reducing it to Hessenberg form, and computing the coefficient recurrence take O(N³) coefficient operations and O(N²) extra space. If you only need the determinant, use [Matrix’s determinant](matrix.html).

[Library Checker: Characteristic Polynomial](https://judge.yosupo.jp/problem/characteristic_polynomial)
