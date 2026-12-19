import atcoder/extra/structure/generalized_slope_trick

var positive = initGeneralizedSlopeTrick[int]()
positive.add_x_minus_a(-1)
positive.add_x_minus_a(0)
positive.add_x_minus_a(0)
positive.shift(1)
let x = int.high div 3 + 1
# Independent formula after shifting: x + 2*(x-1).
let expected = x + (x-1) + (x-1)
doAssert positive.get(x) == expected
doAssert positive.get(4) == 10
var overflow = false
try: discard positive.get(x+2)
except OverflowDefect: overflow = true
doAssert overflow
doAssert positive.get(4) == 10

var negative = initGeneralizedSlopeTrick[int]()
negative.add_a_minus_x(1)
negative.add_a_minus_x(0)
negative.add_a_minus_x(0)
negative.shift(-1)
doAssert negative.get(-x) == expected
doAssert negative.get(-4) == 10
echo "independent weighted hinge sums and shifted states verified"
