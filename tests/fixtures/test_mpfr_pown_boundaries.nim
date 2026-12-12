import atcoder/extra/other/decimal_mpfr

proc clear(z: cmpfr) =
  mpfr_clear(z.re)
  mpfr_clear(z.im)

proc same(z: cmpfr; re, im: float) =
  doAssert system.`==`(mpfr_get_d(z.re, mpfr_rand), re)
  doAssert system.`==`(mpfr_get_d(z.im, mpfr_rand), im)

for value in [-1, 0, 1]:
  let base = newCmpfr(itom(value), itom(0))
  for n in [0, 1, 2, 3, 8]:
    let power = base.pown(n)
    let re = if n == 0: 1 elif value == 0: 0 elif n mod 2 == 0: 1 else: value
    power.same(float(re), 0.0)
    power.clear()
  base.clear()

let oldPrec = mpfr_precision
set_precision(128)
let precise = newCmpfr(ftom(1.0625), ftom(1.125))
set_precision(4)
let copied = precise.pown(1)
copied.same(1.0625, 1.125)
copied.clear()
precise.same(1.0625, 1.125)
set_precision(128)
for n in [-1, low(int)]:
  # The existing negative-exponent path does not compute a reciprocal.
  let legacy = precise.pown(n)
  legacy.same(1.0625, 1.125)
  legacy.clear()
precise.clear()
set_precision(oldPrec)
