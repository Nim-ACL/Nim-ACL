import atcoder/extra/geometry/[closest_pair, geometry_template]
let ps = @[initPoint(-2.5e-10, 0.0), initPoint(0.0, 0.0),
           initPoint(0.0, 0.0), initPoint(2.5e-10, 0.0)]
let value = closest_pair(ps)
echo value
doAssert value == 0.0

# Distinct collinear points and the recursive base cases.
doAssert closest_pair(@[initPoint(2.0, 0.0), initPoint(-3.0, 0.0)]) == 5.0
doAssert closest_pair(@[initPoint(2.0, 0.0), initPoint(-3.0, 0.0),
                        initPoint(1.0, 0.0)]) == 1.0
