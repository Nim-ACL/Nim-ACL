discard """
  cmd: "nim cpp -r $file"
"""
import atcoder/extra/other/decimal_mpfr

for (re, im, expectedRe, expectedIm) in [
    (3.0, 4.0, 2.0, 1.0), (3.0, -4.0, 2.0, -1.0),
    (-4.0, 0.0, 0.0, 2.0), (-4.0, -0.0, 0.0, -2.0),
    (4.0, -0.0, 2.0, -0.0)]:
  let z = newCmpfr(ftom(re), ftom(im))
  let root = sqrt(z)
  doAssert system.`==`(mpfr_get_d(root.re, mpfr_rand), expectedRe)
  doAssert system.`==`(mpfr_get_d(root.im, mpfr_rand), expectedIm)
  if system.`==`(expectedIm, 0.0):
    doAssert sign(root.im) == sign(z.im)
  mpfr_clear(root.re)
  mpfr_clear(root.im)
  mpfr_clear(z.re)
  mpfr_clear(z.im)
