# NTT backend selection for FPS

Choose a concrete transform backend for FiniteFieldElem coefficients. `multiply(a,b)` is the ordinary product entry, while fft/ifft/dot support advanced FPS routines.

## Minimal example

```nim
import atcoder/modint
import atcoder/extra/math/ntt
type Mint = modint998244353
let a = @[Mint(1), Mint(2)]
let b = @[Mint(3), Mint(4)]
doAssert multiply(a, b) == @[Mint(3), Mint(10), Mint(8)]

```

`get_fft_type(T)` selects ParticularModConvolution for a static modulus whose mod-1 has at least 20 trailing zero bits, and ArbitraryModConvolution otherwise. This selection condition proves neither primality nor support for every transform length; FiniteFieldElem is also a structural type constraint.

`fft(seq)`, `ifft(transformed,T)`, `dot(a,b,T)` and `inplace_partial_dot(a,b,slice,T)` are low-level operations. Match backend, length and transform format. Raw transforms require an appropriate power-of-two length and roots of unity; fft does not perform convolution padding. `fft_doubling` extends an existing transform for a compatible backend.

For ordinary multiplication use nonempty inputs and a supported transform length covering n+m-1. Empty-input behavior is not unified across low-level entries; guard emptiness or use ACL convolution. The general-modulus path also requires CRT reconstruction bounds. Length-L NTT costs O(L log L) time and O(L) space; CRT uses a constant factor of three transforms. Use fft for floating coefficients or the [fps facade](fps.html) for convenient Modint imports.

## Pointwise multiplication and mixed imports

Sequence spectra from direct NTT and three-sequence spectra from CRT each resolve to the existing backend for `T`. Use the spectrum as returned by `fft` with that same coefficient type. Pointwise multiplication takes O(L) coefficient operations. `dot` returns a result without changing its inputs. `inplace_partial_dot` changes only the specified slice of its first argument. The quadratic-field backend can be imported alongside this module. Flattened plain and embed output may still encounter helper-name collisions.
