discard """
  cmd: "nim cpp -r $file"
"""

import atcoder/extra/math/modint_asm

let a = initModInt(-3, 17)
let b = initModInt(5, 17)
doAssert $(a * b) == "2"

DMint.setMod(17)
let x = initDMint(5, 17)
let y = initDMint(6, 17)
doAssert $((x * y) + x - y) == "(v: 12)"
