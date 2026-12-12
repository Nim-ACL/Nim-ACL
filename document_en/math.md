# Math

It contains number-theoretic algorithms.

## Minimal Nim example

```nim
import atcoder/math
doAssert pow_mod(-2, 3, 5) == 2
doAssert inv_mod(3, 7) == 5
doAssert crt(@[2, 3], @[3, 5]) == (8, 15)
doAssert crt(newSeq[int](), newSeq[int]()) == (0, 1)
doAssert floor_sum(3, 5, -2, 3) == -1
```

## pow_mod

```nim
pow_mod(x, n, m: int): int
```

It returns $x^n \bmod m$.

**@{keyword.constraints}**

- $0 \le n$
- $1 \le m$

**@{keyword.complexity}**

- $O(\log n)$

## inv_mod

```nim
inv_mod(x, m: int): int
```

It returns an integer $y$ such that $0 \le y < m$ and  $xy \equiv 1 \pmod m$.

**@{keyword.constraints}**

- $\gcd(x, m) = 1$
- $1 \leq m$

**@{keyword.complexity}**

- $O(\log m)$

## crt

```nim
crt(r, m: openArray[int]): (int, int)
```

Given two arrays $r,m$ with length $n$, it solves the modular equation system

$$x \equiv r[i] \pmod{m[i]}, \forall i \in \lbrace 0,1,\cdots, n - 1 \rbrace.$$

If there is no solution, it returns $(0, 0)$. Otherwise, all the solutions can be written as the form $x \equiv y \pmod z$, using integers
$y, z$ $(0 \leq y < z = \mathrm{lcm}(m[i]))$. It returns this $(y, z)$ as a pair. If $n=0$, it returns $(0, 1)$.

**@{keyword.constraints}**

- $|r| = |m|$
- $1 \le m[i]$
- $\mathrm{lcm}(m[i])$ is in `int`.

**@{keyword.complexity}**

- $O(n \log{\mathrm{lcm}(m[i])})$

## floor_sum

```nim
floor_sum(n, m, a, b: int): int
```

It returns $\sum_{i = 0}^{n - 1} \mathrm{floor}(\frac{a \times i + b}{m})$.

**@{keyword.constraints}**

- `0 <= n < 2^32`, `1 <= m < 2^32` on the supported 64-bit target
- Signed a/b are supported; the integer result follows machine-word arithmetic

**@{keyword.complexity}**

- $O(\log{(n+m+a+b)})$

## @{keyword.examples}

@{example.floor_sum_practice}

## Nim integer limits

The return type is Nim int (64 bits on the tested target), not a C++ `ll` alias. `pow_mod` uses Barrett reduction through `high(uint32)`. On 64-bit targets, larger positive moduli representable as `int` use a widened product and require C++ compiler support for `unsigned __int128`. CRT requires the combined modulus to fit. If an exact signed floor_sum is needed, its mathematical answer must also fit int.
