# Floating-point tolerances and comparison

Store per-type tolerances, π and infinity, and compare approximate values and intervals.

## Minimal example

```nim
import atcoder/extra/other/floatutils
let saved = float.getEPS()
float.setEPS(1e-10)
doAssert 1.0 =~ (1.0 + 1e-11)
doAssert 1.0 <~ 2.0
doAssert valid_range(0.0, 1e-11)
let epsilon = machineEpsilon(float)
doAssert 1.0 + epsilon == 1.0
doAssert 1.0 + 2.0 * epsilon > 1.0
float.setEPS(saved)
```

## Recommended API

Use `float.getEPS()` / `float.setEPS(eps)`, `getPi` and `getINF`. Existing approximate comparisons are `=~`, `!=~`, `<~`, `>~`, `<=~`, `>=~`. Initial EPS is 1e-9 for float and 1e-7 for float32. Importing also brings integer/string-to-float converters, which can affect overload resolution.

## Preconditions and limitations

Equality uses absolute difference<EPS and inequality uses difference>EPS, so both are false at an exact EPS boundary. These comparisons do not form a strict total ordering for sorting. valid_range accepts a small absolute width, or a sufficiently small relative width away from zero. Avoid NaN/infinite search endpoints and unsuitable EPS.

## Cost and alternatives

Comparisons/parameter access are O(1). machineEpsilon returns the first halved value for which 1+eps==1, not the usual smallest increment above 1. getParameters exposes a legacy separate tuple, not the staticVar used by getEPS/setEPS. estimateRational tries n denominators and prints improvements to stdout. initPrec for a custom Real requires its arithmetic, π generation and finite precision.

[Examples with existing APIs](../../guide/api_examples.html) · [Version scope](../../guide/version_compatibility.html)
