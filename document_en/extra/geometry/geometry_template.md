# Geometry Template

`geometry_template` provides basic types and functions for two-dimensional geometry.

It supports points, lines, segments, circles, cross products, dot products, ccw classification, intersection tests, distances, and intersection points.

For new code, you can also use the readable facade [`atcoder/extra/geometry/geometry`](./geometry.html).

## Import

~~~nim
import atcoder/extra/geometry/geometry_template
~~~

## Types

~~~nim
type Point[Real]
type Line[Real]
type Segment[Real]
type Circle[Real]
~~~

`Real` is usually a floating-point type such as `float`.

## Point

### Definition

~~~nim
proc initPoint[Real](x, y: Real): Point[Real]
~~~

Returns the point `(x, y)`.

## Line / Segment

### Definition

~~~nim
proc initLine[Real](a, b: Point[Real]): Line[Real]
proc initLine[Real](A, B, C: Real): Line[Real]
proc initSegment[Real](a, b: Point[Real]): Segment[Real]
~~~

The shorthand operators are also available:

~~~nim
proc `--`[Real](a, b: Point[Real]): Line[Real]
proc `!!`[Real](a, b: Point[Real]): Segment[Real]
~~~

## Circle

### Definition

~~~nim
proc initCircle[Real](p: Point[Real], r: Real): Circle[Real]
proc initCircle[Real](a, b, c: Point[Real]): Circle[Real]
~~~

## Basic operations

### Definition

~~~nim
proc cross[Real](a, b: Point[Real]): Real
proc dot[Real](a, b: Point[Real]): Real
proc norm[Real](a: Point[Real]): Real
proc distance[Real](a, b: Point[Real]): Real
proc rotate[Real](theta: Real, p: Point[Real]): Point[Real]
proc radianToDegree[Real](r: Real): Real
proc degreeToRadian[Real](d: Real): Real
~~~

## ccw

### Definition

~~~nim
type CCWState = enum
  ONLINE_FRONT
  CLOCKWISE
  ON_SEGMENT
  COUNTER_CLOCKWISE
  ONLINE_BACK

proc ccw[Real](a, b, c: Point[Real]): CCWState
~~~

## Intersections, distances, and cross points

### Definition

~~~nim
proc parallel[Real](a, b: Line[Real]): bool
proc orthogonal[Real](a, b: Line[Real]): bool

proc intersect[Real](a, b: Line[Real]): bool
proc intersect[Real](a, b: Segment[Real]): bool
proc intersect[Real](a, b: Circle[Real]): int

proc distance[Real](l: Line[Real], p: Point[Real]): Real
proc distance[Real](s: Segment[Real], p: Point[Real]): Real
proc distance[Real](a, b: Segment[Real]): Real

proc crosspoint[Real](a, b: Line[Real]): Point[Real]
proc crosspoint[Real](a, b: Segment[Real]): Point[Real]
proc crosspoint[Real](c: Circle[Real], l: Line[Real]): tuple
proc crosspoint[Real](c1, c2: Circle[Real]): (Point[Real], Point[Real])
~~~

## Example

<!-- nim-line-numbers -->
~~~nim
let
  a = initPoint[float](0.0, 0.0)
  b = initPoint[float](2.0, 2.0)
  c = initPoint[float](0.0, 2.0)
  d = initPoint[float](2.0, 0.0)

let
  l1 = initLine(a, b)
  l2 = initLine(c, d)

doAssert intersect(l1, l2)

let p = crosspoint(l1, l2)

doAssert p.re == 1.0
doAssert p.im == 1.0
~~~

## Complexity

Basic operations are constant time.

## Notes

- Floating-point comparisons use tolerant comparisons.
- This is a practical competitive-programming geometry template, not an exact geometry package.

## Known unintegrated line-predicate issue

The current `intersect(Line,Line)`, including the facade's `intersects`, uses
incorrect signed-cross conditions. For example, the x-axis and the line through
(0,2) and(0,1) meet, but the predicate returns false. It can also return true for
disjoint parallel lines, affecting line-to-line distance. A minimal independent
candidate is under validation; the library body on this consolidation branch
is unchanged. Distinct finite endpoints still reproduce the defect, so this
is not a degenerate-input or out-of-contract case.

The current `intersect(Line,Segment)` also returns false for ordinary endpoint
contact or a collinear nondegenerate segment. A separate one-character candidate
changes `<~` to `<=~` to restore product<EPS. It is being validated independently
from the line-line candidate and has not been integrated into this source body.

## Unique intersection of two lines

For two valid lines, `intersect(l, m)` tests whether their direction vectors are nonparallel under the existing absolute EPS rule. Parallel and coincident lines both return false for this overload. Use distinct endpoints when constructing a line from points.

```nim
import atcoder/extra/geometry/geometry_template

let axis = initLine(1.0, 0.0, 0.0)
let parallelLine = initLine(1.0, 0.0, 3.0)
let crossingLine = initLine(0.0, 1.0, 2.0)
doAssert not intersect(axis, parallelLine)
doAssert intersect(axis, crossingLine)
```
