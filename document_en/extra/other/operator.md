# Operator tuples for configurable algebra

> The floating-zero check fix is unavailable. Take care when an operation uses that check on negative coefficients.

Bundle typed zero, identity and arithmetic operations for consumers such as Matrix.

## Minimal example

```nim
import atcoder/extra/other/operator
const infinity = 1_000_000
const minPlus = getOperator(int):
  zero() = infinity
  unit() = 0
  add(a, b) = min(a, b)
  mult(a, b) = min(infinity, a + b)
doAssert minPlus.zero() == infinity
doAssert minPlus.unit() == 0
doAssert minPlus.add(4, 9) == 4
doAssert minPlus.mult(4, 9) == 13
```

## Recommended API

Define required operations with `const p=getOperator(T): ...`. Canonical DSL names are zero/unit/add/subt/mult/divide/isZero; getters are p.zero(), p.unit(), p.add, p.subt, p.mult, p.div and p.isZero. Existing getDefaultOperator overloads accept T or T plus explicit zero/identity.

## Preconditions and limitations

Using a missing operation triggers a static check. Constructing the tuple does not prove associativity, distributivity or existence of inverses. Matrix products/powers need suitable semiring laws; elimination needs invertible nonzero field pivots. Casting division back to an integer type does not make it a field.

## Cost and alternatives

Each getter is a template calling its operation; cost depends on that operation. Default floating isZero uses abs(x)<1e-7 independently of floatutils EPS. Monoid e/op has different requirements; the interfaces are not forcibly unified.

[Examples with existing APIs](../../guide/api_examples.html) · [Version scope](../../guide/version_compatibility.html)
