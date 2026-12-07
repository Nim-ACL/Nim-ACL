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
