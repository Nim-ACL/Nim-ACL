import atcoder/extra/math/convolution_universal

when not defined(NACL_EXPANDED_CONTRACT):
  static: doAssert not declared(StaticModInt)

for n in [0,1,2,60,61,79]:
  var a = newSeq[int](n)
  var b = newSeq[int](n+1)
  for i in 0..<n: a[i]=i
  for j in 0..<n+1: b[j]=j mod 5
  var expected = newSeq[int](if n==0: 0 else: 2*n)
  for i in 0..<a.len:
    for j in 0..<b.len:
      expected[i+j]+=a[i]*b[j]
  doAssert convolution(a,b)==expected

let alt = convolution(@[-6, 5], @[2, 3], 17'u)
doAssert alt == @[5, 9, 15]
doAssert convolution_ll(@[-6, 5], @[2, 3]) == @[-12, -8, 15]
