# Typed numeric constants

| Module | Input and result |
| --- | --- |
| `primitive_identities`, `primitive_pi` | `zero(T)` and `one(T)` for built-in integers and floats. `pi(T)` for built-in floats. Each returns T and costs O(1). |
| `modint_identities`, `rational_identities` | Typed zero and one for ModInt or integer-based Rational. Set a dynamic modulus before using its values. |
| `bigint_identities`, `mpfr_providers` | Construct owned BigInt or MPFR values, with cost governed by the binding and precision. MPFR uses its own pi at the active precision. |
| `quadratic_identities` | Construct a QF coefficient pair using the base type's zero and, for one, its one. Cost is the base construction cost. |

Import the providers required by the coefficient type. Generic callers may use `mixin zero, one, pi` for call-site lookup. The module set adds no catch-all conversion. MPFR needs the existing native dependency; its release test used Apple Silicon. Existing BigInt plain/embed limitations apply.

The examples use the repository implementation. Formal performance has not been measured.

~~~nim
import atcoder/modint
import atcoder/extra/numeric/[primitive_identities, primitive_pi, modint_identities, quadratic_identities]
import atcoder/extra/math/quadratic_field
type M = modint998244353
type Q = QF[M, 5]
proc unitPair[T](_: typedesc[T]): (T, T) =
  mixin zero, one
  (zero(T), one(T))
doAssert unitPair(int) == (0, 1)
doAssert unitPair(Q) == (Q.init(0), Q.init(1))
doAssert pi(float32) > 3.14'f32
~~~
