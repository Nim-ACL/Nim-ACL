discard """
  cmd: "nim cpp -r $file"
"""
import atcoder/extra/other/decimal_mpfr

for a in -2..2:
  for b in -2..2:
    let scalar = 1.5
    var value = newCmpfr(itom(a), itom(b))
    value += scalar
    doAssert mpfr_get_d(value.re, mpfr_rand) == float(a) + scalar
    doAssert mpfr_get_d(value.im, mpfr_rand) == float(b)
    value -= 0.25
    doAssert mpfr_get_d(value.re, mpfr_rand) == float(a) + 1.25
    doAssert mpfr_get_d(value.im, mpfr_rand) == float(b)
    mpfr_clear(value.re)
    mpfr_clear(value.im)
