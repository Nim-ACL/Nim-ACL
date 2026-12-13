discard """
  cmd: "nim cpp -r $file"
"""
import atcoder/extra/geometry/geometry_template

let originLine = initLine(1.0, 0.0, 0.0)
let reversed = initLine(originLine.b, originLine.a)
for side in [-3.0, 3.0]:
  let other = initLine(1.0, 0.0, side)
  doAssert not intersect(originLine, other)
  doAssert not intersect(reversed, other)
  doAssert distance(originLine, other) == 3.0
let crossingLine = initLine(0.0, 1.0, 2.0)
doAssert intersect(originLine, crossingLine)
doAssert crosspoint(originLine, crossingLine) =~ initPoint[float](0.0, 2.0)
