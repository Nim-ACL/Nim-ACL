# Integer convolution with 128-bit output

`convolution_int128` accepts ordinary integer sequences and combines convolution results from three moduli into `seq[Int128]`.

## Incorrect-result reproducer

> This example reproduces an incorrect result on v0.5.3 and returns the expected result with [the master fix](https://github.com/Nim-ACL/Nim-ACL/commit/81e8f9c477d4f0455ade439fd51d9d7fa9ac3af4).

```nim
import atcoder/extra/math/convolution_int128
import atcoder/extra/numeric/int128

let c = convolution_int128(@[2, 3], @[4, 5])
echo c

doAssert c == @[toInt128(8), toInt128(22), toInt128(15)]
```

## Contract and alternatives

An empty input returns an empty sequence. Other inputs require three convolutions and a reconstruction pass linear in output length. Use [convolution_ll](../../convolution.html) when all outputs fit in signed 64 bits.

## Range of the proposed correction

The corrected implementation requires each true coefficient to lie between −⌊M/2⌋ and ⌊M/2⌋, where M = 59501818244292734739283969 is the product of the three moduli. This range is narrower than Int128. Even nonnegative inputs can give a negative representative when the true coefficient exceeds the bound. The reconstructed value cannot detect that violation. A sufficient bound is the shorter sequence length times the two maximum coefficient magnitudes.

The related reference below may have different prerequisites or a different API. [standard convolution](../../convolution.html)
