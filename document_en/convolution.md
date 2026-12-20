# Convolution

It calculates $(+,\times)$ convolution. Given two arrays $a_0, a_1, \cdots, a_{N - 1}$ and $b_0, b_1, \cdots, b_{M - 1}$, it calculates the array $c$ of length $N + M - 1$, defined by

$$c_i = \sum_{j = 0}^i a_j b_{i - j}$$

## Minimal Nim example

```nim
import atcoder/convolution
import atcoder/modint
type Mint = modint998244353
doAssert convolution(@[1, 2], @[3, 4]) == @[3, 10, 8]
doAssert convolution(@[Mint(1), Mint(2)], @[Mint(3), Mint(4)]) == @[Mint(3), Mint(10), Mint(8)]
doAssert convolution_ll(@[-1, 2], @[3, 4]) == @[-3, 2, 8]
```

## convolution

```nim
convolution(a, b: seq[int], M: static[uint] = 998244353): seq[int]
convolution(a, b: seq[modint998244353]): seq[modint998244353]
```

It calculates the convolution in $\bmod m$. It returns an empty array if at least one of $a$ and $b$ are empty.

**@{keyword.constraints}**

- $2 \leq m \leq 2 \times 10^9$
- $m$ is prime.
- There is an integer $c$ with $2^c | (m - 1)$ and $|a| + |b| - 1 \leq 2^c$.
- (1) `T` is `int`, `uint`, `int`, or `uint`.

**@{keyword.complexity}**

- $O(n\log{n} + \log{\mathrm{mod}})$, where $n = |a| + |b|$.

For static Modint 998244353, the C++ backend can select an AVX2 kernel on Linux AMD64 after checking that the OS enables the required vector state, or a NEON kernel on macOS ARM64. Other targets and unsupported CPUs use the scalar path. No global SIMD compiler flags are required. The kernel accepts power-of-two transform lengths from 128 through $2^{23}$. Transform order, inverse scaling and the short-side cutoff of 60 for convolution are unchanged.

## convolution_ll

```nim
convolution_ll(a, b: seq[int]): seq[int]
```

It calculates the convolution. It returns an empty array if at least one of $a$ and $b$ are empty.

**@{keyword.constraints}**

- $|a| + |b| - 1 \leq 2^{24}$
- All the elements of the array are in `int` after convolution

**@{keyword.complexity}**

- $O(n\log{n})$, where $n = |a| + |b|$.

## @{keyword.examples}

Both programs solve the same practice problem. The integer version uses the default modulus 998244353; the Modint version selects the same modulus through its coefficient type.

@{example.convolution_int_practice}

@{example.convolution_practice}

## Nim overloads

For integer sequences, pass an optional static uint modulus as the third argument, for example `convolution(a,b,998244353'u)`. The generic integer overload returns the same element type T, so each canonical residue must fit T; narrow integer outputs need special care. Static Modint sequences infer their modulus from their type. `convolution_ll` uses Nim int, which is 64 bits on the tested target. For arbitrary target moduli see the separate CRT backend; it has different contracts.

## FFT products and input ownership

`convolution_fft(a, b)` takes two coefficient sequences and returns the product coefficients. It preserves input values and lengths, including when the inputs share storage. Let L be the smallest power of two at least as large as the output length. The modulus must support a length-L NTT. Time is O(L log L), and additional space is O(L). Explicit in-place transforms mutate the supplied sequence. Formal performance measurements and online judge verification are pending.

```nim
import atcoder/[convolution, modint]

type Mint = modint998244353
let a = @[Mint.init(1), Mint.init(2)]
doAssert convolution_fft(a, a) == @[Mint.init(1), Mint.init(4), Mint.init(4)]
doAssert a == @[Mint.init(1), Mint.init(2)]
```
