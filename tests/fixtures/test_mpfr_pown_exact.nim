discard """
  cmd: "nim cpp -r $file"
"""
import atcoder/extra/other/decimal_mpfr
let z = newCmpfr(itom(1), itom(1))
for (exponent, expectedReal, expectedImaginary) in [(0,1,0),(1,1,1),(2,0,2),(3,-2,2),(4,-4,0),(5,-4,-4)]:
  let owned = z.pown(exponent)
  doAssert system.`==`(mpfr_get_d(owned.re,mpfr_rand),float(expectedReal))
  doAssert system.`==`(mpfr_get_d(owned.im,mpfr_rand),float(expectedImaginary))
  mpfr_clear(owned.re)
  mpfr_clear(owned.im)
  doAssert system.`==`(mpfr_get_d(z.im,mpfr_rand),1.0)
mpfr_clear(z.re)
mpfr_clear(z.im)
