# Choosing geometry algorithms

## Choose by task

| Task | Library | Conditions |
|---|---|---|
| Points, vectors, lines, segments, circles | [Geometry Template](../extra/geometry/geometry_template.html) | Dot/cross products, distances and intersections. |
| Convex hulls and polygons | [Polygon](../extra/geometry/polygon.html) | Check orientation, boundary and degenerate-input rules. |
| Closest pair | [Closest Pair](../extra/geometry/closest_pair.html) | Check point-count and duplicate-point handling. |
| Sum of convex shapes | [Minkowski Sum](../extra/geometry/minkowski_sum.html) | Check convexity and vertex-order assumptions. |

## Preconditions and tradeoffs

Epsilon-based floating-point geometry differs from exact integer geometry. Check how absent intersections and coincident objects are represented. Existing proofs and figures remain in individual references.

## Examples and detailed contracts

Follow the references above for minimal examples, type parameters and complexity.

[Library index](../index.html)

## Compose small components

```nim
import std/math
import atcoder/extra/geometry/geometry
let a: Point2[float] = point(0.0, 0.0)
let b = point(3.0, 4.0)
doAssert abs(dist(a,b)-5.0) < 1e-9
doAssert abs(dot(b,b)-25.0) < 1e-9
let edge = segment(a, point(3.0,0.0))
doAssert abs(dist(edge,point(4.0,2.0))-sqrt(5.0)) < 1e-9
let disk: Circle2[float] = circle(a,2.0)
doAssert disk.r == 2.0
```

`geometry` re-exports the existing modules. Import `geometry_template` or the
specific algorithm directly for a smaller scope. `dist` is the existing short
facade spelling of `distance`; no new synonym was added.

This example uses ordinary finite float values. It does not certify arbitrary
coefficient types or degenerate shapes. Distinguish coincident/parallel lines
from a unique intersection, and do not request nonexistent crosspoints. See
the [known unintegrated line-predicate issue](../extra/geometry/geometry.html#known-unintegrated-line-predicate-issue).
`tests/documentation/geometry_components.nim` compares308 point-to-horizontal
line/segment distances against independent analytical formulas.
