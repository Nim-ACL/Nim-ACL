import atcoder/extra/other/decimal_mpfr
var input = newMpfr(0.5)
input.set_prec(12)
var initialized = input.with_val(2.513)
doAssert initialized.is_init() and initialized == input
let expected = newMpfr(2.5126953125)
doAssert initialized == expected
input += 1.0
doAssert initialized == expected and input == newMpfr(3.5126953125)
mpfr_clear(initialized)
doAssert input == newMpfr(3.5126953125)
var zeroResult = input.with_val()
doAssert zeroResult == 0.0 and input == 0.0
mpfr_clear(zeroResult)
mpfr_clear(input)
mpfr_clear(expected)
