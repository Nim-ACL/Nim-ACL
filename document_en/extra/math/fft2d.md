# Modular two-dimensional convolution (2D NTT)

Treat two rectangular arrays as bivariate polynomial coefficients and multiply them. With a supported Modint the transform is a number-theoretic transform, so the calculation has no floating-point rounding.

## Minimal example

```nim
import atcoder/extra/math/[fps, fft2d]

type Mint = modint998244353
let a = @[initFormalPowerSeries[Mint](@[1, 2]),
          initFormalPowerSeries[Mint](@[3, 4])]
let b = @[initFormalPowerSeries[Mint](@[5, 6])]
let c = multiply2d(a, b)
doAssert c == @[initFormalPowerSeries[Mint](@[5, 16, 12]),
                initFormalPowerSeries[Mint](@[15, 38, 24])]
```

## API and requirements

Use `multiply2d(a,b)` for the usual operation. Inputs are rectangular. With both dimensions positive the result has shape `(Ha+Hb-1, Wa+Wb-1)`. Zero height or width gives an empty result. The implementation selects a direct coefficient-pair loop for small cases and can transform the axes differently for narrow inputs. Use `multiply2d_naive` as a reference for small inputs.

`fft2d` and `ifft2d` mutate their input. Height H and width W must both be positive powers of two and supported by the coefficient type's transform. A direct transform costs O(HW(log H + log W)) time with an O(H) column buffer, in addition to backend workspace. Convolution cost depends on the selected path and padding. For one-dimensional inputs use [Convolution](../../convolution.html).
