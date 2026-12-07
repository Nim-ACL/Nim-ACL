# Convolution, FPS and linear recurrences

## Choose by task

| Task | Library | Conditions |
|---|---|---|
| Coefficient convolution | [Convolution](../convolution.html) | Check the modulus and NTT length bounds. |
| FPS inverse, exponential and more | [FPS](../extra/math/fps.html) | Specify precision and constant-term preconditions. |
| Distant term of a known recurrence | [Bostan–Mori coefficient extraction](../extra/math/coef_of_generating_function.html) | Check recurrence order and coefficient-field requirements. |
| Recover a minimal recurrence | [Berlekamp-Massey](../extra/math/berlekamp_massey.html) | Do not apply a field-based implementation directly to composite moduli. |
| Powers of a small transition matrix | [Matrix](../extra/math/matrix.html) | (A ^ k) * v computes the required column-vector action directly. |

## Preconditions and tradeoffs

FPS computation includes a requested precision. Removing trailing zeroes differs from truncating precision. Distinguish polynomial division from formal-series division. The rejected FPS divMod candidate is not integrated.

## Examples and detailed contracts

Follow the references above for minimal examples, type parameters and complexity.

[Library index](../index.html)

## A whole prefix versus one distant term

Use existing operations such as `f.inv(n)` for the first n coefficients and
specify the required coefficient count. For one distant term of an order-d
recurrence, consider the existing
[`(P // Q)[k]`](../extra/math/coef_of_generating_function.html).
Matrix `(A ^ k) * v` is another choice for a small state or semiring transitions.

[Berlekamp–Massey](../extra/math/berlekamp_massey.html) finds a recurrence
consistent with a finite prefix. The problem structure must separately justify
that it predicts every future term. Constant denominators/empty remainders in
rational FPS remain the preserved FPS-R03 issue; no retry was made here.
Follow the detailed reference's safe usage example and limitations.

## Choose convolution by coefficient type and precision

| Product | Choose | Check |
|---|---|---|
| One-dimensional modular coefficients | [Convolution](../convolution.html) | The NTT path needs a modulus compatible with the transform length. Integer inputs to the modular overload still produce residues. |
| Exact signed integer coefficients | [convolution_ll](../convolution.html) | The true coefficients must fit in the signed 64-bit range. |
| Floating-point transform | [FFT](../extra/math/fft.html) | Transformation and rounding introduce error. For exact integer output, use an integer variant within its range. |
| Grids or bivariate polynomials | [2D convolution](../extra/math/fft2d.html) | The inputs are rectangular coefficient arrays over a supported modulus. |

[Integer convolution with 128-bit output](../extra/math/convolution_int128.html) has known incorrect results at the current integration revision. An independent repair candidate is under evaluation.

```nim
import atcoder/[convolution, modint]

let a = @[2, 3]
let b = @[4, 5]
doAssert convolution(a, b, 998244353'u) == @[8, 22, 15]
doAssert convolution_ll(a, b) == @[8, 22, 15]
```

The integer-input overload still instantiates the NTT for small primes. For example, modulus 7 fails during butterfly instantiation.
