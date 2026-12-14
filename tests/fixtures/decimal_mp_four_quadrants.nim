import decimal/[decimal,decimal_lowlevel]
import atcoder/extra/other/decimal_mp
DecimalType.initPrec(34)
let piReference = newDecimal("3.1415926535897932384626433832795029")
let tolerance = newDecimal("1e-30")
for y in [-1,1]:
  for x in [-1,1]:
    let expected = piReference * newDecimal(y * (if x < 0: 3 else: 1)) / newDecimal(4)
    doAssert abs(arctan2(newDecimal(y), newDecimal(x)) - expected) <= tolerance
  doAssert abs(arctan2(newDecimal(y), newDecimal(0)) - piReference * newDecimal(y) / newDecimal(2)) <= tolerance
for negative in [false,true]:
  let y = newDecimal(if negative: "-0" else: "0")
  let expected = if negative: -piReference else: piReference
  doAssert abs(arctan2(y, newDecimal(-1)) - expected) <= tolerance
  let angle = arctan2(y, newDecimal(1))
  doAssert angle == newDecimal(0)
  doAssert (mpd_isnegative(angle[]) != 0) == negative
