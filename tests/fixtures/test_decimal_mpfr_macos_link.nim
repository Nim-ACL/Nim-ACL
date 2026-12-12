# macOS with MPFR and GMP installed. Pass their library search path via --passL.
import atcoder/extra/other/decimal_mpfr

let a = newMpfr("1.5")
let b = newMpfr(2.0)
let product = a * b
let sum = product + 0.25
doAssert a == 1.5 and b == 2.0
doAssert product == 3.0 and sum == 3.25
for v in [a, b, product, sum]:
  mpfr_clear(v)
