discard """
  cmd: "nim cpp -r $file"
"""

import std/algorithm
import atcoder/extra/geometry/[geometry_template, segment_graph]

proc verify(intervals: openArray[(int, int)]) =
  var input: seq[Segment[float]]
  var unitCells: array[7, bool]
  for (a, b) in intervals:
    input.add initSegment(initPoint(float(a), 0.0), initPoint(float(b), 0.0))
    for x in min(a, b)..<max(a, b):
      unitCells[x] = true
  var expected: seq[(int, int)]
  var x = 0
  while x < unitCells.len:
    if not unitCells[x]:
      inc x
      continue
    let start = x
    while x < unitCells.len and unitCells[x]: inc x
    expected.add (start, x)

  input.merge_segments()
  var actual: seq[(int, int)]
  for segment in input:
    doAssert segment.a.im == 0.0 and segment.b.im == 0.0
    actual.add (int(segment.a.re), int(segment.b.re))
  actual.sort()
  doAssert actual == expected

verify([(0, 2), (4, 6), (1, 5)])
verify([(3, 1), (2, 4)])
verify([(0, 2), (2, 3), (5, 6)])
verify([(0, 2), (0, 2)])
verify([])
verify([(3, 1)])

var samples: seq[(int, int)]
for a in 0..3:
  for b in a + 1..4:
    samples.add (a, b)
for a in samples:
  for b in samples:
    for c in samples:
      verify([a, b, c])

let horizontal = initSegment(initPoint(0.0, 0.0), initPoint(4.0, 0.0))
let offsetSegment = initSegment(initPoint(1.0, 1.0), initPoint(2.0, 1.0))
let crossing = initSegment(initPoint(2.0, -1.0), initPoint(2.0, 2.0))
var separate = @[horizontal, offsetSegment, crossing]
separate.merge_segments()
doAssert separate.len == 3
