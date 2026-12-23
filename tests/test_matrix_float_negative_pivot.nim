import atcoder/extra/math/matrix
import atcoder/extra/other/operator

type M = DynamicMatrixType(float)
let a = M.init([[-2.0]])
let b = M.init([[1.0]])
doAssert a.determinant == -2.0
doAssert not a.equals(b) and not b.equals(a)
doAssert (a*a.inv).equals(M.unit(1))
const custom = getDefaultOperator(float,0.0,1.0)
doAssert not custom.isZero(-2.0)
doAssert custom.isZero(-0.00000001) and custom.isZero(0.00000001)
doAssert not custom.isZero(-0.0000001) and not custom.isZero(0.0000001)
