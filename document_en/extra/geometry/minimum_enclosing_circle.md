# Minimum enclosing circle

Find the smallest circle enclosing a set of planar points. For the triangle below, the radius is √2.

## Minimal example

```nim
import std/options
import atcoder/extra/geometry/[geometry, minimum_enclosing_circle]

let points = [point(0.0, 0.0), point(2.0, 0.0), point(0.0, 2.0)]
let solution = minimumEnclosingCircle(points).get
doAssert abs(solution.r * solution.r - 2.0) < 1.0e-9
```

## API and requirements

`minimumEnclosingCircle(points: openArray[Point[float64]]): Option[Circle[float64]]` returns `none` for an empty input and a radius-zero circle for a single point. It preserves the input and supports repeated and collinear points. A returned circle has center `p` and radius `r`. Import `geometry` to construct points or use its other geometry operations.

Coordinates and intermediate values must remain finite. Floating-point containment is approximate. The implementation uses an incremental algorithm with a fixed pseudo-random shuffle of a copy of the input. Expected O(N) time describes a uniformly shuffled order. The fixed implementation has an O(N³) worst case and uses O(N) extra space.

For the diameter of a point set, see the [convex hull and convex diameter](polygon.html) operations. They solve a different problem: the farthest pair does not determine the minimum circle for every point set.

[Library Checker: Minimum Enclosing Circle](https://judge.yosupo.jp/problem/minimum_enclosing_circle)
