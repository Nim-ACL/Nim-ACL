import atcoder/extra/geometry/[polygon, geometry_template]
let poly = @[initPoint(-1.0, -1.0), initPoint(2.0, 0.0), initPoint(-1.0, 1.0)]
let cut = convex_cut(poly, initLine(initPoint(0.0, 0.0), initPoint(1.0, 0.0)))
for p in cut: echo p.toString()
doAssert cut == @[initPoint(2.0, 0.0), initPoint(-1.0, 1.0), initPoint(-1.0, 0.0)]

let axis = initLine(initPoint(0.0, 0.0), initPoint(1.0, 0.0))
let above = initPoint(1.0, 1.0)
let below = initPoint(1.0, -1.0)
let left = initPoint(-2.0, 0.0)
let right = initPoint(3.0, 0.0)
doAssert convex_cut(newSeq[typeof(left)](), axis).len == 0
doAssert convex_cut(@[left, right], axis) == @[left, right]
doAssert convex_cut(@[left, right, above], axis) == @[left, right, above]
doAssert convex_cut(@[left, below, right], axis) == @[left, right]
let near = initPoint(0.0, -2.5e-10)
doAssert convex_cut(@[left, near, right], axis) == @[left, near, right]
