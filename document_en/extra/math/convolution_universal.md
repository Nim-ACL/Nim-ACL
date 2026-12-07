# Convolution for extensible coefficient fields

Convolve sequences over a field supplying power-of-two roots. The standard integer entry point has a type-resolution limitation.

## Known failure reproducer

> **Known library failure** The v0.5.3 check failed with Nim 1.6.20, 2.2.4, 2.2.10. Use [Convolution](../../convolution.html) for modular convolution with a supported modulus.

```nim
import atcoder/extra/math/convolution_universal

let c = convolution(@[1, 2], @[3, 4])
doAssert c == @[3, 10, 8]
```

On Nim 2.2.10, this example compiles and stops at an assertion in the module. See [standard Convolution](../../convolution.html) for a standalone runnable example.

## Contract and alternatives

`convolution` uses the coefficient type’s `get_pow2_root`, with direct multiplication for short sequences and transforms for larger ones. Costs are O(nm) or O(L log L) for transform length L. The example below fails a compile-time type constraint on all three tested versions. Use [standard convolution](../../convolution.html) for ordinary integer sequences.

The related reference below may have different prerequisites or a different API. [standard convolution](../../convolution.html)
