# Graph of intersecting segments

Use segment endpoints and intersections as vertices and join consecutive vertices along each segment.

## Minimal example

```nim
import std/algorithm

import atcoder/extra/geometry/[geometry_template, segment_graph]

let a = initSegment(initPoint(0.0, 0.0), initPoint(2.0, 0.0))
let b = initSegment(initPoint(1.0, -1.0), initPoint(1.0, 1.0))
let (vertices, adj) = segment_arrangement(@[a, b])
doAssert vertices.len == 5 and adj.len == 5
var degree4 = 0
for neighbors in adj:
  if neighbors.len == 4: inc degree4
doAssert degree4 == 1
```

## Contract and alternatives

`segment_arrangement` returns vertices and adjacency lists. For n segments, k candidate points before sorting and v unique vertices, this takes O(n²+k log k+nv) time. Intersection enumeration skips parallel pairs. Consider `merge_segments` first if overlapping collinear segments should be merged. Point comparisons are sensitive to floating-point tolerance. For a single pair, use [Geometry Template](geometry_template.html).

## Merging segments

`merge_segments` joins collinear segments that overlap or touch at an endpoint. When a segment connects previously separate pieces, the operation checks earlier candidates again. A zero-length segment behaves as a point and is absorbed if it lies on another segment. Endpoints use the existing EPS-aware lexicographic order. The order of the output sequence is unspecified. Predicates use the geometry module's existing tolerance. The running time is O(n²).

```nim
import atcoder/extra/geometry/[geometry_template, segment_graph]

proc segment(left, right: float): Segment[float] =
  initSegment(initPoint(left, 0.0), initPoint(right, 0.0))

var segments = @[segment(2, 0), segment(4, 6), segment(1, 5), segment(3, 3)]
segments.merge_segments()
doAssert segments.len == 1
doAssert segments[0].a == initPoint(0.0, 0.0)
doAssert segments[0].b == initPoint(6.0, 0.0)
```
