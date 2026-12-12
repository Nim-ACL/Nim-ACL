discard """
  cmd: "nim cpp -r $file"
"""

import std/os
import atcoder/extra/other/decimal_mpfr

let input = newCmpfr(itom(2), itom(3))
let operation = if paramCount() == 0: "both" else: paramStr(1)
template checkResult(resultValue: cmpfr, expectedReal: float) =
  block:
    let owned = resultValue
    doAssert mpfr_get_d(owned.re, mpfr_rand) == expectedReal
    doAssert mpfr_get_d(owned.im, mpfr_rand) == 3.0
    mpfr_clear(owned.re)
    mpfr_clear(owned.im)
    doAssert mpfr_get_d(input.re, mpfr_rand) == 2.0
    doAssert mpfr_get_d(input.im, mpfr_rand) == 3.0
case operation
of "plus": checkResult(input + 2.0, 4.0)
of "minus": checkResult(input - 2.0, 0.0)
else:
  checkResult(input + 2.0, 4.0)
  checkResult(input - 2.0, 0.0)
mpfr_clear(input.re)
mpfr_clear(input.im)

let savedPrecision = mpfr_precision
set_precision(128)
let precise = newCmpfr(itom(2), newMpfr("1.000000000001"))
set_precision(4)
let preserved = precise + 2.0
doAssert system.`==`(mpfr_cmp(preserved.im, precise.im), 0.cint)
mpfr_clear(preserved.re)
mpfr_clear(preserved.im)
doAssert system.`>`(mpfr_get_d(precise.im, mpfr_rand), 1.0)
mpfr_clear(precise.re)
mpfr_clear(precise.im)
set_precision(savedPrecision)
