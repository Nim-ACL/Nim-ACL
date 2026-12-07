# Reusable ProductTree evaluation

> This example fails its expected-value check with Nim 1.6.20 and ORC. Use Nim 2.2.

> Import `std/sequtils` explicitly when needed by v0.5.3 generic instantiations.

Build a product tree for evaluation, switching to Horner evaluation for small remainders.

## Minimal example

> **Nim version or configuration restriction** The v0.5.3 check failed with Nim 1.6.20. It ran with Nim 2.2.4, 2.2.10 (C++, ORC, checks enabled).

```nim
import std/sequtils
import atcoder/modint
import atcoder/extra/math/[ntt, formal_power_series]
type Mint = modint998244353
import atcoder/extra/math/multipoint_evaluation_slow
let f = initFormalPowerSeries[Mint](@[1, 2, 3])
let xs = initFormalPowerSeries[Mint](@[0, 1, 2, 1])
doAssert f.multipointEvaluation(xs) == initFormalPowerSeries[Mint](@[1, 6, 17, 6])
let tree = initProductTree(xs)
doAssert multipointEvaluationImpl(f, xs, tree) == f.multipointEvaluation(xs)
doAssert f.multipointEvaluation(newSeq[Mint]()).len == 0
```

## Recommended API

Normally use `f.multipointEvaluation(xs)`. For repeated evaluation on the same points, existing APIs are `let tree=initProductTree(xs)` and `multipointEvaluationImpl(f,xs,tree)`. Infer the private ProductTree type instead of naming it in user code.

## Preconditions and limitations

This example uses Modint satisfying FiniteFieldElem and an NTT backend. Keep xs identical to the points used to build the tree; do not combine it with another point set. The wrapper returns empty for empty xs and xs.len zeros for empty f. The lower-level Impl requires a matching valid tree. Field concepts do not prove field axioms or primality.

## Complexity and choosing an alternative

With a fast backend the product tree costs O(M(m) log m), storing O(m log m) coefficients. The word slow does not establish a performance ranking. These examples check the existing API; they do not retry a previously rejected performance study.

[Convolution/FPS/recurrence guide](../../guide/polynomials.html) · [Verification-problem mapping](../../guide/library_checker_coverage.html)
