discard """
  cmd: "nim cpp -r $file"
"""

import std/algorithm
import atcoder/extra/geometry/[geometry_template, segment_graph]

proc horizontal(l, r: float): Segment[float] =
  initSegment(initPoint(l, 0.0), initPoint(r, 0.0))

proc check(intervals: openArray[(int, int)]) =
  var ordered: seq[(int, int)]
  var inputs: seq[Segment[float]]
  for (a, b) in intervals:
    ordered.add (min(a, b), max(a, b))
    inputs.add horizontal(float(a), float(b))
  ordered.sort()
  var expected: seq[(int, int)]
  for (a, b) in ordered:
    if expected.len == 0 or expected[^1][1] < a:
      expected.add (a, b)
    else:
      expected[^1][1] = max(expected[^1][1], b)
  inputs.merge_segments()
  var actual: seq[(int, int)]
  for s in inputs:
    doAssert s.a.re <= s.b.re and s.a.im == 0.0 and s.b.im == 0.0
    actual.add (int(s.a.re), int(s.b.re))
  actual.sort()
  doAssert actual == expected, $intervals

check([(1, 1), (0, 3)])
check([(0, 3), (1, 1)])
check([(0, 0), (0, 0), (3, 3)])

var allIntervals: seq[(int, int)]
for a in 0..3:
  for b in 0..3: allIntervals.add (a, b)
for a in allIntervals:
  for b in allIntervals:
    for c in allIntervals:
      check([a, b, c])

let offLine = initPoint(2.0, 1.0)
var differentLines = @[initSegment(offLine, offLine), horizontal(0, 4)]
differentLines.merge_segments()
doAssert differentLines.len == 2

var near = @[horizontal(0, 1), horizontal(1.0 + 1e-10, 2)]
near.merge_segments()
doAssert near.len == 1 and near[0].a == initPoint(0.0, 0.0) and near[0].b == initPoint(2.0, 0.0)
var gap = @[horizontal(0, 1), horizontal(1.0 + 1e-7, 2)]
gap.merge_segments()
doAssert gap.len == 2
