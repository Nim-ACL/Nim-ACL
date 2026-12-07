# Single-modulus NTT backend

Connect ACL butterfly/convolution to the fft/ifft/dot interface used by FPS. Prefer [ntt](ntt.html) or ordinary convolution unless an explicit backend is needed.

## Minimal example

```nim
import atcoder/modint
import atcoder/extra/math/particular_mod_convolution
type Mint = modint998244353
let a = @[Mint(1), Mint(2), Mint(0), Mint(0)]
let b = @[Mint(3), Mint(4), Mint(0), Mint(0)]
let transformed = ParticularModConvolution.dot(
  ParticularModConvolution.fft(a), ParticularModConvolution.fft(b))
doAssert ParticularModConvolution.ifft(transformed) == @[Mint(3), Mint(10), Mint(8), Mint(0)]

```

`fft` / `inplace_fft` perform the forward transform; `ifft` / `inplace_ifft` normalize the inverse by the inverse length. `dot` multiplies corresponding transformed entries, and `inplace_partial_dot` changes a selected Slice. Use supported power-of-two lengths and matching transform formats. Raw transforms do not pad. Inverse length must be a unit.

`convolution(type,a,b)` delegates to ACL convolution. `ntt_doubling` doubles an existing transform and also needs the larger root of unity. The standard 998244353 modulus supports transform lengths through 2^23. This is not an arbitrary/composite-modulus backend.

A length-L transform takes O(L log L) time and O(L) output/working storage; pointwise products take O(L). The API does not add deep cloning for aliased sequences/reference elements beyond normal Nim value and ownership rules.
