import atcoder/extra/math/matrix
import atcoder/extra/other/operator

type Encoded = distinct int
const field = getOperator(Encoded):
  zero() = Encoded(0)
  unit() = Encoded(2)
  add(a,b) = Encoded((int(a)+int(b)) mod 5)
  subt(a,b) = Encoded((int(a)+5-int(b)) mod 5)
  mult(a,b) = Encoded((3*int(a)*int(b)) mod 5)
  isZero(a) = int(a) == 0
type Mat = DynamicMatrixType(Encoded,field)
type Fixed = StaticMatrixType(Encoded,field)
for x in 0..4:
  for y in 0..4:
    let a = Mat.init(@[@[Encoded(x),Encoded(y)]])
    for factor in 0..4:
      let b = a * Encoded(factor)
      var c = a
      c *= Encoded(factor)
      var fixedA = Fixed.init([[Encoded(x),Encoded(y)]])
      fixedA *= Encoded(factor)
      doAssert int(b[0,0]) == (3*x*factor) mod 5
      doAssert int(b[0,1]) == (3*y*factor) mod 5
      doAssert b.equals(c)
      doAssert int(fixedA[0,0]) == int(c[0,0])
      doAssert int(fixedA[0,1]) == int(c[0,1])
      doAssert int(a[0,0]) == x and int(a[0,1]) == y
    let other=Mat.init(@[@[Encoded(y),Encoded(x)]])
    doAssert a.equals(other) == (x==y)
echo "125 explicit provider scales and 25 equality cases"
