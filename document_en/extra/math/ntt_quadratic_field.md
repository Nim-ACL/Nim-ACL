# Number-theoretic transforms over quadratic extensions

Work with a one-dimensional sequence of modular pairs a+b√d. The transform acts separately on the a and b components over the base modulus. [2D NTT](fft2d.html) instead transforms a rectangular grid along two axes.

## Minimal example

> **Nim version or configuration restriction** The v0.5.3 check failed with Nim 1.6.20. It ran with Nim 2.2.4, 2.2.10 (C++, ORC, checks enabled).

```nim
import atcoder/modint
import atcoder/extra/math/[quadratic_field, ntt_quadratic_field]

type E = QF[modint998244353, 3]
let a = @[E.init(1, 1), E.init(1)]
let b = @[E.init(1, -1), E.init(2)]
let values = multiply_naive(a, b)
let expected = @[E.init(-2), E.init(3, 1), E.init(2)]
doAssert values.len == expected.len
for i in 0..<values.len:
  doAssert values[i].a == expected[i].a and values[i].b == expected[i].b
```

## Usage and requirements

Use `multiply_naive` for short, nonempty sequences. It takes O(nm) time and returns n+m−1 coefficients. The low-level `inplace_fft` and `inplace_ifft` take a nonempty sequence of power-of-two length L. The base type must support a root of unity of that length. Divide by L after the inverse transform to normalize the result. Each transform uses O(L log L) time and O(L) auxiliary storage.

The example was checked with Nim 2.2.4 and 2.2.10. `ifft(spectrum, E)` returns the unnormalized inverse, so a forward and inverse transform gives L times the original input. `multiply_fft` normalizes its own result. Plain and embed retain the existing `get_pow2_root` name collision when flattening dependencies. Normal imports and bundle passed the inverse regression.

## Forward and inverse transform

```nim
import atcoder/modint
import atcoder/extra/math/[quadratic_field, ntt_quadratic_field]

type Quad = QF[modint998244353, 5]
let input = @[Quad.init(2, 3), Quad.init(4, 5)]
let restored = input.fft().ifft(Quad)
doAssert restored == @[Quad.init(4, 6), Quad.init(8, 10)]
```

fft_doubling and inplace_fft_doubling extend a nonempty length-L transform to the transform of the zero-padded coefficients at length 2L. The base modulus must support length 2L. The inverse is normalized before deriving the additional frequency terms. Time is O(L log L), with O(L) temporary storage. The existing get_pow2_root collision in plain and embed remains.

## Example — FFT doubling

```nim
import atcoder/modint
import atcoder/extra/math/[quadratic_field, ntt_quadratic_field]
type Coeff = QF[modint998244353, 5]
let inputValues = @[Coeff.init(1, 2), Coeff.init(3, 4)]
let extended = fft_doubling(fft(inputValues))
doAssert extended == fft(inputValues & @[Coeff.init(0), Coeff.init(0)])
```

## FFT products and input ownership

`multiply_fft(a, b)` takes two coefficient sequences and returns the product coefficients. It preserves input values and lengths, including when the inputs share storage. Let L be the smallest power of two at least as large as the output length. The modulus must support a length-L NTT. Time is O(L log L), and additional space is O(L). Explicit in-place transforms mutate the supplied sequence. Formal performance measurements and online judge verification are pending.

## Empty inputs and zero polynomials

`multiply(a, b)`, `multiply_naive(a, b)`, and `multiply_fft(a, b)` take two coefficient sequences. If either sequence is empty, they return an empty sequence in O(1) time. With two nonempty inputs, the result contains `a.len + b.len - 1` coefficients, even when all coefficients are zero.


```nim
import atcoder/modint
import atcoder/extra/math/[quadratic_field, ntt_quadratic_field]

type Q = QF[modint998244353, 5]
let empty = newSeq[Q]()
let zeros = @[Q.init(0), Q.init(0)]
let a = @[Q.init(2), Q.init(3)]
doAssert multiply(empty, a).len == 0
doAssert multiply(zeros, a) == @[Q.init(0), Q.init(0), Q.init(0)]
```

Formal performance measurements and online judge verification are pending.

## Pointwise multiplication and mixed imports

Pass two spectra of the same quadratic coefficient type and that exact type to `dot` or `inplace_partial_dot`. Lengths must agree and the slice must be in bounds. `dot` allocates one result sequence of length L and does not change the inputs. The in-place operation updates only the requested part of its first argument. Both operations are linear in the number of spectrum entries they process. The ordinary NTT backend can be imported alongside this module.
