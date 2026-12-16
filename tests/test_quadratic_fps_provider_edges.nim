# Include the module to exercise provider selection without allocating enormous series.
include ../src/atcoder/extra/math/fps_quadratic

useStaticModInt(M17, 17)
useStaticModInt(M257, 257)
type Q = QF[M257,3]
type Fast = modint998244353
type FastQ = QF[Fast,5]

doAssert chooseQuadraticConvolution(M17,60,61)==naiveQuadratic
doAssert chooseQuadraticConvolution(M17,61,61)==crtQuadratic
doAssert chooseQuadraticConvolution(M257,61,61)==directQuadratic
doAssert chooseQuadraticConvolution(M257,128,129)==directQuadratic
doAssert chooseQuadraticConvolution(M257,129,129)==crtQuadratic
doAssert chooseQuadraticConvolution(M17,1 shl 23,(1 shl 23)+1)==crtQuadratic
try:
  discard chooseQuadraticConvolution(M17,(1 shl 23)+1,(1 shl 23)+1)
  doAssert false
except ValueError as e:
  doAssert e.msg == "no compatible quadratic convolution provider for this modulus and length"

proc checkProduct(n,m: int) =
  var a,b: seq[Q]
  for i in 0..<n: a.add(Q.init(i mod 5-2,i mod 3-1))
  for j in 0..<m: b.add(Q.init(j mod 7-3,j mod 4-2))
  var expected = newSeq[Q](n+m-1)
  for i,x in a:
    for j,y in b: expected[i+j] = expected[i+j]+x*y
  doAssert multiplyQuadraticSplit(a,b) == expected
for pair in [(60,61),(61,61),(128,129),(129,129)]:
  checkProduct(pair[0],pair[1])

# The two public failure paths remain distinct even for a very large degree.
try:
  discard @[FastQ.init(0)].inv((1 shl 23)+1)
  doAssert false
except ValueError as e:
  doAssert e.msg == "quadratic series constant must be a unit"
try:
  discard @[FastQ.init(1)].inv((1 shl 23)+1)
  doAssert false
except ValueError as e:
  doAssert e.msg == "quadratic FPS inverse exceeds the selected direct NTT provider"
