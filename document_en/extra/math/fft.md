# Real-coefficient convolution (FFT)

Multiply two polynomials with real coefficients using the floating-point fast Fourier transform. Use a tolerance when comparing the result to an expected value.

## Minimal example

```nim
import atcoder/extra/math/fft

let c = multiply(@[1.0, 2.0], @[3.0, 4.0])
doAssert c.len == 3
for i, expected in [3.0, 10.0, 8.0]:
  doAssert abs(c[i] - expected) < 1.0e-9
```

## API and requirements

Use `multiply(a,b)` for ordinary convolution. Both inputs must be nonempty. The result has length `a.len + b.len - 1`. The lower-level `fft(a)` and `ifft(spectrum, float)` operate on a nonempty power-of-two length. The inverse returns the real components. Pointwise `dot` requires spectra of equal length.

For the smallest power of two L at least as large as the result, time is O(L log L) and workspace is O(L). The public transforms share mutable cached twiddle factors and permutation data, so use serial calls. Use [Convolution](../../convolution.html) for exact integer or modular results.
