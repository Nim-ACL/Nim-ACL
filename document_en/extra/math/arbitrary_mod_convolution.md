# Modint convolution via three NTT primes

Transform under 167772161, 469762049 and 754974721, then use Garner reconstruction into the target modulus. This supports Modint coefficients, not an arbitrary coefficient ring.

## Minimal example

```nim
import atcoder/modint
import atcoder/extra/math/arbitrary_mod_convolution
type Mint = modint1000000007
let a = @[Mint(1), Mint(2)]
let b = @[Mint(3), Mint(4)]
doAssert ArbitraryModConvolution.convolution(a, b) == @[Mint(3), Mint(10), Mint(8)]

```

`ArbitraryModConvolution.convolution(a,b)` computes the full product. Low-level fft returns a tuple of three transformed sequences; dot, inplace_partial_dot and `ifft[T](...,deg)` operate on that representation. ArbitraryModFFTElem is the three-residue element type. Match lengths/formats and provide appropriate padding before raw transforms.

Supply nonempty convolution inputs: the current implementation has no guard normalizing the empty-product length. The common transform-length limit is 2^24. Ensure the lifted nonnegative integer coefficients can be uniquely reconstructed from the product of the three primes and that uint intermediates fit. “Arbitrary modulus” does not mean unlimited coefficients or lengths.

For required transform length L, time is O(L log L) and storage O(L), with a constant factor over one modulus. Use ParticularModConvolution for a directly supported modulus, or [ntt](ntt.html) for automatic FPS backend selection.
