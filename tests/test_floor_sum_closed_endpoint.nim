import atcoder/extra/math/floor_sum_general
import atcoder/extra/numeric/int128
let upper = high(int)
let lower = low(int)
doAssert floor_sum_of_linear_polynomial[int,0,0,int](upper..upper,0,0,1)[0][0]==1
doAssert floor_sum_of_linear_polynomial[int,0,0,int](lower..lower,0,0,1)[0][0]==1
doAssert floor_sum_of_linear_polynomial[int,0,0,int](upper..(upper-1),0,0,1)[0][0]==0
let wide = floor_sum_of_linear_polynomial[Int128,2,0,int](upper..upper,0,0,1)
doAssert wide[0][0]==Int128(1)
doAssert wide[1][0]==Int128(upper)
doAssert wide[2][0]==Int128(upper)*Int128(upper)
let maxWide = parseInt128("170141183460469231731687303715884105727")
doAssert floor_sum_of_linear_polynomial[Int128,0,0,Int128](maxWide..maxWide,0,0,1)[0][0]==Int128(1)
