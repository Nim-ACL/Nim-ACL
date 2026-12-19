# Choose a way to work with formal power series

Start with coefficients in increasing degree order. With the published sequence API, the list [1,2,3] represents 1+2x+3x². A stored trailing zero contributes to the length and may matter to an API with a requested precision.

| Task | Imports and example |
|---|---|
| Construct or truncate a published FPS | atcoder/modint and atcoder/extra/math/formal_power_series. Use type F = FormalPowerSeries[Mint], F.init(@[1,2,3]) and f.pre(n) for the first n coefficients. |
| Use the normal fast product | Also import atcoder/extra/math/ntt, then use f*g. The default provider depends on the coefficient type. |
| Balanced multiplication of many series | Also import atcoder/extra/other/fold_operators. Use polys.allProd() or foldAssociative(polys, multiplication operator). For polynomial multiplication the operands stay in their original order. |
| QF coefficients | Import atcoder/extra/math/quadratic_field and fps_quadratic. Use type Q = Mint{5}, a coefficient such as Q.init(1,1), and multiplyQuadraticSplit(f,g) when you want the published split product. Invertible norms are a separate requirement for inverse operations. |
| Matrix[FPS] | See the [complete binary-word example](../extra/math/matrix_fps_walks.html). Its transition coefficients are ordinary FPS, arithmetic is truncated after each product, and the column state is transformed with A.pow(k,v). |
| Evaluate a polynomial | Import atcoder/extra/math/polynomial for polynomial.eval(f,x). For a polynomial of degree D and M arbitrary points, repeated evaluation takes O((D+1)M). Import chirp_z for geometric points A, A·W, A·W² and so on, with a supported provider and invertible nonzero W on the fast path. |

QF separates the algebra used for coefficients from the multiplication algorithm. [ABC381 G](https://atcoder.jp/contests/abc381/tasks/abc381_g) is a practical example of this combination: use quadratic coefficients in the Binet representation, form a product of linear factors, then evaluate on geometric points. Use the problem's ring and the transform capacity to decide whether the fast evaluation conditions hold. The complete public-API example is examples/math/fps_routes.nim. See the [official ABC381 G editorial](https://atcoder.jp/contests/abc381/editorial/11416).

If type inference cannot align FPS and polynomial aliases across modules, use polynomial.eval[Mint](seq[Mint](f), x) as in the complete example.

## Opt-in construction and explicit backends

This example constructs a polynomial and chooses the direct provider for its square.

```nim
import atcoder/modint
import atcoder/extra/math/[formal_power_series, fps_literal, fps_backend_998244353]

type
  Mint = modint998244353
  F = FormalPowerSeries[Mint]

enableFpsLiterals(F, Mint)
let t = polynomialX(Mint)
let f = F{t^2 + 3*t + 2}
let g = product(Direct998, f, f)
doAssert g == F{4, 12, 13, 6, 1}
```

Import atcoder/extra/math/fps_literal for opt-in construction. After importing it and the normal FPS type and Modint, enableFpsLiterals(F,Mint) in each scope where it is needed. F{1,2,3} takes coefficients, F{@[1,2,3]} takes a sequence, and let t = polynomialX(Mint) allows F{t^2+3*t+2}. Enable each type once in a lexical scope. The exponent limit 32 and the 257 intermediate coefficients bound only this short-expression construction. Use normal sequence construction at arbitrary supported FPS lengths.

Import atcoder/extra/math/fps_backend_998244353 or atcoder/extra/math/fps_backend_qf for explicit selection. For modulus 998244353, product(Direct998,f,f) requests the supported backend without enabling the literal syntax. With the matching QF type, product(DirectQf,q,q) selects the QF backend. For nonempty, supported operands, the current direct kernels use the naive product when min(len(a), len(b)) <= 60. The transform length, coefficient type, and invertibility requirements determine whether a request is accepted. The published default operators remain available.

Both APIs operate on the existing seq representation. Each can be used independently. The complete combined example is examples/math/fps_published_combined.nim. For nonempty products, the two direct providers require len(a) + len(b) - 1 <= 2^23. Direct998 provides inverse, exponential, logarithm and nonnegative power. DirectQf supports the modint998244353 quadratic type with D = 5, product and inverse. Inverse requires a unit constant term, tested on the norm for QF. Capacity and algebraic precondition failures produce ValueError. An unsupported coefficient type fails overload resolution at compile time. Other moduli can still use the normal CRT route.

The published Chirp Z requires an invertible ratio only on the path that uses its inverse. For QF, this condition applies to the norm in the base ring. A zero ratio, a constant, and a single point have separate evaluation routes. Transform capacity is a provider implementation limit. Choose repeated Horner evaluation explicitly for other inputs.
