discard """
  cmd: "nim cpp -r $file"
"""

import atcoder/extra/math/bigint

let zero = initBigInt(0)
for text in ["0", "00", "-0", "-0000000000"]:
  let value: bigint = text
  doAssert value == zero and not (value != zero)
  doAssert not (value < zero) and not (value > zero)
  doAssert value.size == 0 and $value == "0"
  doAssert value + initBigInt(-12) == initBigInt(-12)
  doAssert value * initBigInt(-12) == zero
doAssert (initBigInt("-00012")).to_int == -12
