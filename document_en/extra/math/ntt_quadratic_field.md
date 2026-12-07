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

The example was checked with Nim 2.2.4 and 2.2.10. In the current implementation, `ifft` passes an extra argument to the inverse transform. This prevents instantiation of `multiply_fft` and of `multiply`, which refers to it. Nim 1.6.20 fails during type resolution in the underlying [quadratic extension module](quadratic_field.html).
