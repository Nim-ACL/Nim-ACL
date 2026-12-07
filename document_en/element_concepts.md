# Element Concepts

Use `RingElem` and `FieldElem` to constrain expressions available to a generic
routine. **These are structural checks, not proofs of associativity, invertibility,
finite cardinality or a prime modulus.**

<a id="element-concepts-example"></a>

## Minimal example

```nim
import atcoder/[element_concepts, modint]

proc quotient[T: FieldElem](a, b: T): T =
  a / b

doAssert quotient(6.0, 2.0) == 3.0
let a = modint998244353.init(6)
let b = modint998244353.init(2)
doAssert quotient(a, b).val == 3
```

The caller must supply an invertible denominator. This is not a checked-division
API. A complete executable example is saved as
`tests/documentation/algebra_contracts.nim` on the local development branch;
it need not exist on the published master branch yet.

<a id="element-concepts-api"></a>

## Recommended APIs and expressions

| API | Structural requirement |
|---|---|
| `HasInitInt` | `T.init(0)` is a valid expression |
| `HasIntConverter` | `T(0)` is a valid expression |
| `AdditiveGroupElem` | `x+y`, `x-y` and `-x` return T; either integer-construction check succeeds |
| `MultiplicativeGroupElem` | `x*y` and `x/y` return T; integer construction is available |
| `RingElem` | Addition, subtraction, multiplication, negation, `+=`, `-=` and `*=`; integer construction |
| `FieldElem` | `RingElem`, `x.inv()` and `x/y` returning T, plus `x/=y` |
| `FiniteFieldElem` | `FieldElem` plus a valid `T.mod` expression |
| `hasInf` | A valid `T(Inf)` expression |

The two construction concepts only require the expressions to exist.
`FiniteFieldElem` does not check primality or constrain the modulus expression's
return type or range. For a floating type, `inv(a)` computes `T(1)/a`, and
`T.init(a)` performs the ordinary numeric conversion.
`ATCODER_ELEMENT_CONCEPTS_HPP` is an import guard constant.

<a id="element-concepts-contracts"></a>

## Preconditions and complexity

- `int` satisfies `RingElem`, but ordinary division is not closed in the same
  integer type, so it does not satisfy `FieldElem`. Avoid integer overflow separately.
- `float` satisfies `FieldElem`. Rounding, nonassociativity, NaN/Inf and division
  by zero retain their ordinary floating-point behavior.
- Both `modint998244353` and `StaticModInt[12]` structurally satisfy
  `FiniteFieldElem`. Five is a unit modulo12; six is not. Algorithms that require
  a field cannot therefore accept every composite-modulus instantiation merely
  because the concept matches.
- Boolean and min-plus semirings need not supply subtraction. Prefer an existing
  operation/identity parameter interface where supported, rather than pretending
  they are rings.
- Concepts constrain compilation. They do not change the complexity of element
  operations, check settings, copies or numerical stability.

## Choosing a related library

Element concepts describe expressions on an element type. [Monoid](monoid.html)
packages operations, identities and actions for structures such as segment trees.
Also check the operation-specific requirements of
[Matrix](extra/math/matrix.html) and [FPS](extra/math/formal_power_series.html).

Related learning: [range-query guide](guide/range_queries.html) and
[AAL coverage](guide/atcoder_algorithm_lectures_coverage.html).
