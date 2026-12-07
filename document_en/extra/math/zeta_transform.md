# Subset and superset transforms

Aggregate values over subsets or supersets and undo that transform.

> The current baseline fails during import on Nim 2.2.4/2.2.10 while checking a default callback. This example ran on Nim 1.6.20. Explicit callbacks do not bypass the newer-version failure. No implementation repair has been adopted.

## Minimal example

> **Nim version or configuration restriction** The v0.5.3 check failed with Nim 2.2.4, 2.2.10. It ran with Nim 1.6.20 (C++, ORC, checks enabled).

```nim
import std/sequtils
import atcoder/extra/math/zeta_transform
let f = @[1, 2, 3, 4]
let subsets = zeta_subset(f)
let supersets = zeta_superset(f)
doAssert subsets == @[1, 3, 4, 10]
doAssert supersets == @[10, 6, 7, 4]
doAssert movius_subset(subsets) == f
doAssert movius_superset(supersets) == f
```

## Recommended API

Use `zeta_subset(f)` / `zeta_superset(f)` for sums. `movius_subset` / `movius_superset` are the existing inverse names, including that spelling. The static bool in `zeta_transform(f, subset)` / `movius_transform(f, subset)` selects supersets when false and subsets when true.

## Preconditions and limitations

Use a positive power-of-two length. The openArray input is copied into the returned sequence. The example explicitly imports std/sequtils to supply toSeq used by the current generic implementation. Aggregation requires a commutative associative operation; inversion needs the corresponding additive group. Merely accepting a callback does not establish those laws.

## Complexity and choosing an alternative

O(n log n) operations and O(n) extra space. On Nim 1.6.20, for a custom subt use `movius_transform(f, true, subt)` explicitly. The forwarding failure in `movius_subset(f, subt)` is tracked as a separate baseline bug; it does not change the default subtraction example.

[Convolution/FPS/recurrence guide](../../guide/polynomials.html) · [Verification-problem mapping](../../guide/library_checker_coverage.html)
