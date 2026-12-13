discard """
  cmd: "nim cpp -r $file"
"""
import atcoder/extra/other/decimal_mpfr

const expectedPi = 3.141592653589793
for (y, x, expected) in [
    (0, 1, 0.0), (1, 0, expectedPi/2), (1, -1, 3.0*expectedPi/4),
    (-1, -1, -3.0*expectedPi/4), (-1, 1, -expectedPi/4)]:
  let my = itom(y)
  let mx = itom(x)
  let realAngle = arctan2(my, mx)
  doAssert system.abs(mpfr_get_d(realAngle, mpfr_rand)-expected) < 1e-14
  let z = newCmpfr(mx, my)
  let complexAngle = arg(z)
  doAssert system.abs(mpfr_get_d(complexAngle, mpfr_rand)-expected) < 1e-14
  mpfr_clear(realAngle)
  mpfr_clear(complexAngle)
  mpfr_clear(z.re)
  mpfr_clear(z.im)
  mpfr_clear(mx)
  mpfr_clear(my)
