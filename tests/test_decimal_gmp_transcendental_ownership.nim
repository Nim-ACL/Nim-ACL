import std/math as st
import gmp
import atcoder/extra/other/[decimal,decimal_gmp]
proc compare(actual: Decimal, expected:float) =
  doAssert abs(mpf_get_d(actual[])-expected)<1e-12
let raw = 0.25
proc value(x:float):Decimal = newDecimal(x)
Decimal.initPrec(96)
for x in [-0.5, -0.25, 0.0, 0.25, 0.5]:
  let input = value(x)
  let alias = input
  compare(sin_impl(input), st.sin(x))
  compare(alias, x)
  compare(arcsin(input), st.arcsin(x))
  compare(alias, x)
  compare(arccos(input), st.arccos(x))
  compare(alias, x)
