# Opt-in literal syntax for a small FPS

Import atcoder/extra/math/fps_literal and explicitly enable the overloads for a sequence-backed FPS and its coefficient type in the current scope.

```nim
type Mint = modint998244353
type F = FormalPowerSeries[Mint]
block:
  enableFpsLiterals(F, Mint)
  let t = polynomialX(Mint)
  let f = F{t^2 + 3*t + 2}
  let g = F{2, 3, 1}
  doAssert f == g
```

F{} is empty; F{0} stores one coefficient. F{a,b,c} constructs from coefficients, F{@[a,b,c]} constructs from a sequence, and F{expr} extracts the coefficients of a small typed expression. Existing F.init and explicit F(a) syntax stay available. The value produced by polynomialX(Mint) has type PolynomialExpression[Mint]. Its variable name is ordinary lexical scope. Arithmetic is typed, so static Modint values from different moduli are rejected. Runtime-modulus types are outside this candidate. An ordinary integer can be constructed into the selected modular coefficient type. The integer example uses seq[int], since the existing FormalPowerSeries type requires FieldElem, which Nim int does not satisfy. QF literal arithmetic is outside this candidate.

Addition, subtraction, negation, multiplication and a compile-time exponent in 0..32 are supported. The multiplication limit is 257 intermediate coefficients and excess raises ValueError. Coefficient lists and arrays follow normal allocation limits. Addition is linear, multiplication is quadratic in the input coefficient lengths, and binary exponentiation uses O(log exponent) products with actual cost depending on the growing intermediate lengths. Cancelled leading coefficients are kept as zeros. These are construction operations for short formulas; use the normal FPS algorithms for large products. All operations evaluate coefficient expressions in ordinary Nim argument order. Existing aliases of the same seq type share the overloads only in the enabled scope. See examples/math/fps_literal_usage.nim for the full runnable program.

Enable a given FPS and coefficient type at most once in a lexical scope. Repeating the same declaration in one scope makes the injected operators ambiguous. Separate scopes can enable the same type independently, and distinct static Modint types can share a scope.
