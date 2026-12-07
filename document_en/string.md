# String

> Use strings or `seq[int]` with Z Algorithm in v0.5.3. This release does not contain the fix that returns `seq[int]` for arbitrary element types.

It contains string algorithms.

Let `s` be a string.
We denote the substring of `s` between $a$-th and $b - 1$-th character by `s[a..b)`.

## Minimal Nim example

```nim
import atcoder/string
let s = "banana"
let sa = suffix_array(s)
doAssert sa == @[5, 3, 1, 0, 4, 2]
doAssert lcp_array(s, sa) == @[1, 3, 0, 0, 2]
doAssert z_algorithm("aaaa") == @[4, 3, 2, 1]
doAssert suffix_array("").len == 0
```

## suffix_array

```nim
suffix_array(s: string): seq[int]
suffix_array[T](s: seq[T]): seq[int]
suffix_array(s: seq[int], upper: int): seq[int]
```

Given a string `s` of length $n$, it returns the suffix array of `s`.
Here, the suffix array `sa` of `s` is a permutation of $0, \cdots, n-1$ such that `s[sa[i]..n) < s[sa[i+1]..n)` holds for all $i = 0,1, \cdots ,n-2$.

**@{keyword.constraints}**

- $0 \leq n \leq 10^8$
- (2) T supports consistent ordering and equality; the Nim extension is not restricted to C++ integer aliases.
- (3) $0 \leq \mathrm{upper} \leq 10^8$
- (3) $0 \leq x \leq \mathrm{upper}$ for all elements $x$ of $s$.

Complexity

- (1) $O(n)$-time
- (2) $O(n \log n)$-time, $O(n)$-space
- (3) $O(n + \mathrm{upper})$-time

## lcp_array

```nim
lcp_array(s: string, sa: seq[int]): seq[int]
lcp_array[T](s: seq[T], sa: seq[int]): seq[int]
```

Given a string `s` of length $n$, it returns the LCP array of `s`.
Here, the LCP array of `s` is the array of length $n-1$, such that the $i$-th element is the length of the LCP (Longest Common Prefix) of `s[sa[i]..n)` and `s[sa[i+1]..n)`.

**@{keyword.constraints}**

- `sa` is the suffix array of `s`.
- $1 \leq n \leq 10^8$
- (2) T supports equality; integer aliases are examples rather than the complete Nim type contract.

**@{keyword.complexity}**

- $O(n)$

## z_algorithm

```nim
z_algorithm(s: string): seq[int]
z_algorithm[T](s: seq[T]): seq[int]
```

Given a string of length $n$, it returns the array of length $n$, such that the $i$-th element is the length of the LCP (Longest Common Prefix) of `s[0..n)` and `s[i..n)`.

**@{keyword.constraints}**

- $0 \leq n \leq 10^8$
- (2): `T` is `int`, `uint`, `int`, or `uint`

**@{keyword.complexity}**

- $O(n)$

## Nim examples and element types

On v0.5.3 the suffix-array and LCP sequence overloads return indices or lengths. Use `seq[int]` for the Z array of an integer sequence. `suffix_array` needs a consistent ordering and equality; `lcp_array` and `z_algorithm` only compare elements for equality. ACL's documented integer types include signed and unsigned 32/64-bit values. Nim's generic overloads can also use other types with those operations.


`lcp_array` requires nonempty input and the corresponding suffix array. Empty input is valid for `suffix_array` and `z_algorithm`. String overloads operate on bytes, not Unicode code points. Generic suffix-array construction takes O(n log n); bounded integer input `suffix_array(a, upper)` takes O(n + upper). LCP and Z take O(n).

## @{keyword.examples}

@{example.sa_usage}

@{example.sa_practice}
