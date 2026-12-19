import atcoder/modint
import atcoder/extra/math/[ntt, chirp_z]
type
  C = StaticModInt[15]
  D = DynamicModInt[124]
  M = modint998244353
proc evaluateCases[T]() =
  let f = @[T.init(7),T.init(4),T.init(2)]
  doAssert ChirpZ(f,T.init(0),3,T.init(2)) == @[T.init(23),T.init(7),T.init(7)]
  let expected = @[T.init(23),T.init(23),T.init(23)]
  doAssert ChirpZ(f,T.init(1),3,T.init(2)) == expected
  doAssert ChirpZ(f,T.init(2),2,T.init(2)) == @[T.init(23),T.init(55)]
  doAssert ChirpZ(f,T.init(1),0,T.init(2)).len == 0
  doAssert ChirpZ(@[T.init(7)], T.init(5), 2, T.init(2)) == @[T.init(7), T.init(7)]
  doAssert ChirpZ(@[T.init(7),T.init(1)], T.init(5), 1, T.init(2)) == @[T.init(9)]
  doAssert ChirpZ(newSeq[T](), T.init(5), 2, T.init(2)) == @[T.init(0), T.init(0)]
proc rejects[T]() =
  var rejected = false
  try:
    discard ChirpZ(@[T.init(7),T.init(4)],T.init(5),2,T.init(2))
  except ValueError:
    rejected = true
  doAssert rejected
D.setMod(15)
evaluateCases[C]()
evaluateCases[D]()
evaluateCases[M]()
rejects[C]()
rejects[D]()
echo "Chirp Z zero and unit contracts passed"

import atcoder/extra/math/[quadratic_field, ntt_quadratic_field]
type Q = M{1}
let q = Q.init(1, 1)
doAssert ChirpZ(@[Q.init(2), Q.init(3)], q, 1, Q.init(4)) == @[Q.init(14)]
doAssert ChirpZ(@[Q.init(2), Q.init(3)], Q.init(2), 2, Q.init(4)) == @[Q.init(14), Q.init(26)]
var rejectedNorm = false
try:
  discard ChirpZ(@[Q.init(2), Q.init(3)], q, 2, Q.init(4))
except ValueError:
  rejectedNorm = true
doAssert rejectedNorm

var rejectedLength = false
try:
  discard ChirpZ(@[M.init(2), M.init(3)], M.init(2), high(int))
except ValueError as ex:
  rejectedLength = ex.msg == "ChirpZ convolution length is not representable"
doAssert rejectedLength
