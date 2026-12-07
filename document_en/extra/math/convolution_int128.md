# Integer convolution with 128-bit output (known incorrect results)

`convolution_int128` accepts ordinary integer sequences and combines convolution results from three moduli into `seq[Int128]`.

## Incorrect-result reproducer

> **Known library failure** The v0.5.3 check failed with Nim 1.6.20, 2.2.4, 2.2.10. Use [convolution_ll](../../convolution.html) if the coefficients fit in signed 64 bits.

```nim
import atcoder/extra/math/convolution_int128
import atcoder/extra/numeric/int128

let c = convolution_int128(@[2, 3], @[4, 5])
echo c

doAssert c == @[toInt128(8), toInt128(22), toInt128(15)]
```

## Contract and alternatives

Even this small positive example disagrees with the expected `@[8, 22, 15]` on Nim 1.6.20, 2.2.4 and 2.2.10. An empty input returns an empty sequence. Other inputs require three convolutions and a reconstruction pass linear in output length. Use [convolution_ll](../../convolution.html) when all outputs fit in signed 64 bits.

## Range of the proposed correction

The candidate requires each true coefficient to lie between −⌊M/2⌋ and ⌊M/2⌋, where M = 59501818244292734739283969 is the product of the three moduli. This range is narrower than Int128. Even nonnegative inputs can give a negative representative when the true coefficient exceeds the bound. The reconstructed value cannot detect that violation. A sufficient bound is the shorter sequence length times the two maximum coefficient magnitudes. The verified candidate is awaiting integration.

The related reference below may have different prerequisites or a different API. [standard convolution](../../convolution.html)
