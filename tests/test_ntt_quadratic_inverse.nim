discard """
  cmd: "nim cpp -r $file"
"""

import atcoder/modint
import atcoder/extra/math/[quadratic_field, ntt_quadratic_field]

type Quad = QF[modint998244353, 5]
let unitSpectrum = @[Quad.init(1), Quad.init(1), Quad.init(1), Quad.init(1)]
doAssert unitSpectrum.ifft(Quad) == @[Quad.init(4), Quad.init(0), Quad.init(0), Quad.init(0)]
let input = @[Quad.init(1,2),Quad.init(3,4),Quad.init(5,6),Quad.init(7,8)]
let transformed = input.fft()
let restored = transformed.ifft(Quad)
for i, z in restored:
  doAssert z == input[i] * 4
doAssert unitSpectrum == @[Quad.init(1), Quad.init(1), Quad.init(1), Quad.init(1)]
let left = @[Quad.init(2,1), Quad.init(3,-1)]
let right = @[Quad.init(1,2), Quad.init(4,0)]
doAssert multiply_fft(left, right) == @[Quad.init(12,5), Quad.init(1,9), Quad.init(12,-4)]
