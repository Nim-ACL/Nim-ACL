# Rational generating-function coefficients: Bostan–Mori

## What it does

Extract one coefficient of P(x)/Q(x) by repeatedly halving the requested index.
This is useful for a distant term of a linear recurrence, rather than computing
an entire FPS prefix.

## Minimal example

```nim
import atcoder/extra/math/[fps, coef_of_generating_function]
type Mint = modint998244353
let numerator = initFormalPowerSeries[Mint](@[0, 1])
let denominator = initFormalPowerSeries[Mint](@[1, -1, -1])
let fibonacci = numerator // denominator
doAssert fibonacci[10] == Mint(55)
```

## Recommended APIs

| API | Meaning |
|---|---|
| `P // Q` | Construct the existing `RationalFormalPowerSeries[T]` |
| `r[k]` | Zero-based coefficient; k must be nonnegative and fit int |
| `r.num`, `r.den` | Public numerator/denominator coefficient sequences |
| `r+s`, `r*s` | Rational addition/multiplication; no automatic cancellation |

Keep the existing import and names; no extra Bostan–Mori alias is needed.

## Contracts and complexity

Coefficient operations must form a commutative field as well as satisfying the
existing syntactic FieldElem interface. Q is nonempty and
its constant coefficient is a unit. The example uses prime Modint and the
existing NTT backend, including its modulus and transform-length limits.

For `a[n] = c[0]*a[n-1] + ... + c[d-1]*a[n-d]`, use
Q=`[1,-c[0],...,-c[d-1]]` and the first d coefficients of a*Q for P.
Only the initial d values are needed to construct P. d may be an order upper
bound rather than the shortest possible order. Keep P at stored length d and
Q at d+1.

For this proper-fraction storage form, the time is O(M(d) log(k+2)), where
M(d) is multiplication cost, with O(d) working coefficients plus backend
workspace. Improper fractions additionally invoke the existing polynomial
division. Mutating the public sequences changes the rational function;
reference-valued coefficients are not deep-cloned.

### Preserved unresolved issue FPS-R03

Some valid constant denominators or exact polynomial divisions leave an empty
remainder, after which the existing code accesses P[0]. This is a valid-input
implementation defect, not a redefinition of the input contract. A previous
Phase2 correctness prototype remains unadopted after its combined candidate
failed fixed performance gates. No retry was made in this phase.

The example uses stored P.len<Q.len and Q.len>=2. For a finite polynomial,
read its coefficient sequence directly and return zero beyond its length;
avoid routing the normalized constant-denominator case through this defect.

## Applications and alternatives

Use FPS `inv(n)` and multiplication for a whole short prefix. Use `(P // Q)[k]`
for a distant recurrence term. [Berlekamp–Massey](berlekamp_massey.html) recovers
a recurrence from initial values, but its field algorithm is not a general
composite-modulus solution. [Matrix](matrix.html) is an alternative when a state
transition is more natural.

## Learning and verification

[Lecture](https://info.atcoder.jp/entry/algorithm_lectures/linearly_recurrent_sequence_kth_term) ·
[Library Checker](https://judge.yosupo.jp/problem/kth_term_of_linearly_recurrent_sequence)

`tests/documentation/rational_recurrence.nim` compares3,900 terms against a
direct recurrence and Fibonacci against independent fast doubling. The old
FPS-R03 reproduction and decision evidence is preserved.
