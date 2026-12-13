import atcoder/extra/math/floor_sum_general
import std/math
for a in -3..3:
  for b in -2..2:
    for md in 1..4:
      var expected: array[2,array[2,int]]
      for x in -2..4:
        let y = floorDiv(a*x+b,md)
        expected[0][0] += 1
        expected[1][0] += x
        expected[0][1] += y
        expected[1][1] += x*y
      doAssert floor_sum_of_linear_polynomial[int,1,1,int](-2..4,a,b,md) == expected

import atcoder/extra/numeric/int128

for a in -3..3:
  for b in -2..2:
    for md in 1..4:
      var expected: array[2,array[2,Int128]]
      for x in -2..4:
        let y = floorDiv(a*x+b,md)
        expected[0][0] += 1
        expected[1][0] += x
        expected[0][1] += y
        expected[1][1] += x*y
      doAssert floor_sum_of_linear_polynomial[Int128,1,1,Int128](
        Int128(-2)..Int128(4),Int128(a),Int128(b),Int128(md)) == expected
