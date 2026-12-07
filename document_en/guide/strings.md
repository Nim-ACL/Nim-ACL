# Choosing string algorithms

## Choose by task

| Task | Library | Conditions |
|---|---|---|
| Suffix order and LCP | [String](../string.html) | suffix_array / lcp_array; distinguish Unicode code points from UTF-8 bytes. |
| Prefix matches | [Z algorithm](../string.html) | z_algorithm; check empty input behavior. |
| Fast substring comparison | [Rolling Hash](../extra/string/rolling_hash.html) | Hash equality can collide. |
| Palindrome radii | [Manacher](../extra/string/manacher.html) | Check the conventions for odd and even lengths. |

## Preconditions and tradeoffs

Lexicographically minimal reordering usually needs a problem-specific greedy argument. General string routines do not solve arbitrary constrained reorderings.

## Examples and detailed contracts

Follow the references above for minimal examples, type parameters and complexity.

[Library index](../index.html)

## Count distinct substrings with existing operations

The calculation in [AtCoder practice2 I](https://atcoder.jp/contests/practice2/tasks/practice2_i)
uses the existing `suffix_array` and `lcp_array`; no wrapper is added.
In suffix order, remove the prefix lengths already shared with the preceding
suffix. Subtracting adjacent LCP lengths from N(N+1)/2 counts each distinct
substring once. Use int64 for the answer. Handle the empty input before
calling `lcp_array`, which requires n>=1.

```nim
import atcoder/string

proc countDistinctSubstrings(s: string): int64 =
  if s.len == 0: return 0
  let sa = suffix_array(s)
  let lcp = lcp_array(s, sa)
  let n = int64(s.len)
  result = n * (n + 1) div 2
  for length in lcp: result -= int64(length)

doAssert suffix_array("banana") == @[5, 3, 1, 0, 4, 2]
doAssert lcp_array("banana", suffix_array("banana")) == @[1, 3, 0, 0, 2]
doAssert countDistinctSubstrings("banana") == 15

let pattern = "aba"
let text = "ababa"
# This example uses '#' outside both alphabets and a nonempty pattern.
let joined = pattern & "#" & text
let z = z_algorithm(joined)
var positions: seq[int]
for i in pattern.len + 1 ..< joined.len:
  if z[i] >= pattern.len: positions.add(i - pattern.len - 1)
doAssert positions == @[0, 2]
```

## Types, complexity and search choices

- String indices refer to bytes. Convert to code points first if that is the intended alphabet.
- The string suffix-array overload uses a fixed byte alphabet. The bounded-integer
  overload costs O(N+upper); the general comparable-seq overload includes sorting
  for coordinate compression and costs O(N log N).
- `lcp_array` and `z_algorithm` are linear. Supply the correct suffix permutation
  for the same input to the LCP routine.
- This Z example assumes a nonempty pattern and a separator absent from both
  alphabets. Do not blindly use `#` for arbitrary input.
- For only the first match, consider `std/strutils.find`. Use the existing
  [KnuthMorrisPratt](../extra/string/knuth_morris_pratt.html) for all matches and
  [Aho-Corasick](../extra/string/aho_corasick.html) for multiple patterns.
- Hash equality remains probabilistic; a Rolling Hash is not a deterministic
  equality certificate.

`tests/documentation/string_selection.nim` contains the same kernel and Z example.
A separate set-of-substrings oracle checks3,280 inputs over a three-letter
alphabet of length0..7, plus the four public samples. These are local checks,
not an online AC certificate or a large-input speed measurement.

[Library Checker: Number of Substrings](https://judge.yosupo.jp/problem/number_of_substrings) ·
[Suffix Array](https://judge.yosupo.jp/problem/suffixarray) ·
[Z Algorithm](https://judge.yosupo.jp/problem/zalgorithm)
