discard """
  cmd: "nim cpp -r $file"
"""

import atcoder/extra/structure/wavelet_matrix

let values = @[3, 0, 3, 1, 2]
let raw = initWaveletMatrix(values, 2)
let signedValues = @[17, -4, 17, 0, 5]
let compressed = initCompressedWaveletMatrix(signedValues, 2)

for r in 0 .. values.len:
  for upper in -2 .. 22:
    var countRaw, countCompressed, equalRaw: int
    for i in 0 ..< r:
      if values[i] < upper: inc countRaw
      if signedValues[i] < upper: inc countCompressed
      if values[i] == upper: inc equalRaw
    doAssert raw.rank(upper, r) == equalRaw
    doAssert raw.range_freq(0 ..< r, upper) == countRaw
    doAssert compressed.range_freq(0 ..< r, upper) == countCompressed
  for l in 0 .. r:
    for lower in -6 .. 18:
      for upper in lower .. 19:
        var expected = 0
        for i in l ..< r:
          if lower <= signedValues[i] and signedValues[i] < upper: inc expected
        doAssert compressed.range_freq(l ..< r, lower, upper) == expected

doAssert raw.prev_value(0 ..< values.len, 4) == 3
doAssert raw.next_value(0 ..< values.len, -1) == 0
doAssert compressed.prev_value(0 ..< values.len, 18) == 17
doAssert compressed.next_value(0 ..< values.len, 18) == -1

let fullWidth = initWaveletMatrix(@[0'u8, 128'u8, 255'u8], 8)
doAssert fullWidth.range_freq(0 ..< 3, 255'u8) == 2
doAssert fullWidth.rank(255'u8, 3) == 1
