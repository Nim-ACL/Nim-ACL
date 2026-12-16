import atcoder/[modint, convolution]
import atcoder/extra/math/[quadratic_field, ntt_quadratic_field, ntt, formal_power_series]
type
  M = modint998244353
  Q = M{5}
let empty = newSeq[Q]()
let a = @[Q.init(2,1)]
let b = @[Q.init(3,1)]
for (left,right) in [(empty,empty),(empty,a),(a,empty)]:
  doAssert ntt_quadratic_field.multiply(left,right).len == 0
  doAssert ntt_quadratic_field.multiply_naive(left,right).len == 0
  doAssert ntt_quadratic_field.multiply_fft(left,right).len == 0
  doAssert (left * right).len == 0
  var modified = left
  modified *= right
  doAssert modified.len == 0
doAssert ntt_quadratic_field.multiply(a,b) == @[a[0]*b[0]]
# Nonempty FPS multiplication on Nim 1.6.20 ORC is covered separately.
let zeros = newSeq[Q](3)
let result = ntt_quadratic_field.multiply(zeros, a & b)
doAssert result == newSeq[Q](4)
doAssert zeros.len == 3
doAssert convolution(newSeq[M](),@[M.init(1)]).len == 0
echo "QF empty contract passed"
