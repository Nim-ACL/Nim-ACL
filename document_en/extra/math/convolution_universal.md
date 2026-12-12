# Convolution for extensible coefficient fields

Convolve sequences over a field supplying power-of-two roots. The integer overload accepts an optional modulus.

## Example

```nim
import atcoder/extra/math/convolution_universal

let c = convolution(@[1, 2], @[3, 4])
doAssert c == @[3, 10, 8]
```

With the v0.5.3 tag, this standalone import fails type resolution.

## Contract and alternatives

`convolution` uses the coefficient type’s `get_pow2_root`. It uses direct multiplication in O(nm) for short inputs and an O(L log L) number-theoretic transform of length L for longer inputs. The default integer modulus is 998244353.

Use ordinary imports or the Expander’s bundle mode alongside [standard Convolution](../../convolution.html), Convolution Int128, ParticularMod, or ArbitraryMod. Plain and embed flatten the module namespaces, so the standard and Universal public names collide.
