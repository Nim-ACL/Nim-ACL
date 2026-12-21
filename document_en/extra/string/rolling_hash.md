# Substring rolling hashes

Use prefix hashes modulo 2^61-1 for substring comparisons, concatenation and LCP. `initRollingHash(s,base=1000000007'u)` takes a static uint base; compare/combine hashes with the same base. This implementation assumes a 64-bit uint.

The base is reduced modulo the hash modulus for arithmetic, while its original value remains part of the static type. Use the same static base for comparisons. Integer concatenation reduces the value produced by conversion to a machine word; byte input stays on the bounded append path.

`h[l ..< r]` returns a PartialRollingHash containing length as well as hash. Closed Slices and backward indices work with normalized endpoints 0≤l≤r≤s.len. Partial equality compares both fields. `&` concatenates compatible partial hashes and supports char/string prefixes and suffixes. String concatenation preserves the original base, including empty strings.

`LCP(a,b,p1,p2)` binary-searches the common prefix of two ranges. **Hash equality does not prove exact string equality.** The default base is fixed rather than automatically randomized. Use direct comparison, KMP or suffix arrays when collisions are unacceptable. Characters and indices are bytes.

Building prefixes takes O(N) time/space. Powers are cached globally per base and grow through the maximum requested length: the first request for length L can incur O(L) extra construction. After caching, partial extraction/partial concatenation cost O(1), and LCP needs O(log min(length1,length2)) comparisons. Concatenating a string also needs its hash construction. Do not mutate public hashed/len fields inconsistently.

## Minimal example

```nim
import atcoder/extra/string/rolling_hash
let h = initRollingHash("abacaba")
doAssert h[0 ..< 3] == h[4 ..< 7]
doAssert h.LCP(h, 0 ..< 7, 4 ..< 7) == 3
doAssert (h[0 ..< 2] & "a") == h[0 ..< 3]
doAssert (h[0 ..< 3] & h[3 ..< 7]) == h[0 ..< 7]
```
