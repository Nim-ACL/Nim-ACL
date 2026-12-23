import std/math
import atcoder/extra/math/matrix
import atcoder/extra/other/operator

type Mat = DynamicMatrixType(float64)
var tested = 0
for a in -3..3:
  for b in -3..3:
    for c in -3..3:
      for d in -3..3:
        let m = Mat.init(@[@[float64(a), float64(b)], @[float64(c), float64(d)]])
        let det = float64(a*d-b*c)
        doAssert abs(m.determinant-det) < 1e-10
        if det != 0:
          let r = m.inv()
          for i, numer in [d, -b, -c, a]:
            doAssert abs(r[i div 2,i mod 2]-float64(numer)/det) < 1e-10
        inc tested
echo tested
