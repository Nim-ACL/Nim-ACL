discard """
  cmd: "nim cpp -r $file"
"""

import atcoder/extra/math/bigint

let value = initBigInt(true, newSeq[int32]())
doAssert not value.neg and value.dat.len == 0
doAssert value == initBigInt()
doAssert -value == value and $value == "0"
let negative = initBigInt(true, @[7'i32])
doAssert negative.neg and negative.to_int == -7
