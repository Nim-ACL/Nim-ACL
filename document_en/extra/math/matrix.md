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

Choose an element type with `StaticMatrixType` or `DynamicMatrixType` and construct with `init`. Products require matching inner dimensions. Powers require a square matrix and a nonnegative exponent, and take O(n³ log k) for a dense square matrix. Use `inv` on an invertible matrix over a field. For v0.5.3, use the equivalent vector product in the example. [Convolution and FPS guide](../../guide/polynomials.html)

## Apply a matrix power to a vector

`pow(A, k, v)` requires a square matrix `A`, an integer `k >= 0`, and a compatible vector `v`. It returns `A^k * v` in left-to-right coefficient order. For `k = 0`, it returns the value of `v`. Neither input is mutated. Dense matrix squaring costs O(n³ log k), and there are at most O(log k) matrix-vector products costing O(n²) apiece. The vector update completes before replacing the previous vector.

With the matrix and vector from the example, `doAssert a.pow(10, v)[1] == 55`. Formal performance and online judge behavior remain unmeasured.

Keeping the product in a scoped temporary also preserves operand lifetime on supported compilers. The mathematical assignment is valid, but Nim 1.6.20 ARC/ORC can release the old buffer before the product reads it. The implementation completes the product and moves its result without an additional vector-sized copy.

[Complete Matrix[FPS] example](matrix_fps_walks.html)

An empty collection of rows constructs a 0×0 matrix. Use `M.init(rows, cols)` to distinguish 0×N and N×0 shapes.

The default floating-point zero predicate uses absolute magnitude below `1e-7` and is independent of the pivot sign.

Scalar multiplication uses the declared mult operator, and equals uses the declared subt and isZero operators. When the corresponding operation is absent in a custom provider, the existing native-type fallback applies. Determinant and elimination routines also use native subtraction if a provider leaves `subt` unspecified.
