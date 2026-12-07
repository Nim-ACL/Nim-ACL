# matrix

Multiply and exponentiate matrices, or compute determinants and inverses over a field.

## Minimal runnable example

```nim
import atcoder/modint
import atcoder/extra/math/matrix
type M = StaticMatrixType(modint998244353)
let a = M.init([[1, 1], [1, 0]])
let v = M.initVector([1, 0])
doAssert ((a ^ 10) * v)[1] == 55
```

## Requirements and alternatives

Choose an element type with `StaticMatrixType` or `DynamicMatrixType` and construct with `init`. Products require matching inner dimensions. Powers require a square matrix and a nonnegative exponent, and take O(n³ log k) for a dense square matrix. Use `inv` on an invertible matrix over a field. v0.5.3 does not provide `tryInv` or the vector overload of `pow`; use `(a ^ k) * v` as shown. [Convolution and FPS guide](../../guide/polynomials.html)
