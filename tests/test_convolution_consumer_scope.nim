discard """
  cmd: "nim cpp -r $file"
"""

import atcoder/modint
import atcoder/extra/numeric/int128
import atcoder/extra/math/arbitrary_mod_convolution
import atcoder/extra/math/convolution_int128
import atcoder/extra/math/convolution_universal
import atcoder/extra/math/particular_mod_convolution

type Mint = StaticModInt[998244353]
let a = @[Mint.init(2), Mint.init(3)]
let b = @[Mint.init(4), Mint.init(5)]
let expected = @[Mint.init(8), Mint.init(22), Mint.init(15)]
doAssert convolution_universal.convolution(a, b) == expected
doAssert ParticularModConvolution.convolution(a, b) == expected
doAssert ArbitraryModConvolution.convolution(a, b) == expected

let exact = convolution_int128(@[2, 3], @[4, 5])
doAssert exact.len == 3
doAssert exact[0].toInt == 8 and exact[1].toInt == 22 and exact[2].toInt == 15
