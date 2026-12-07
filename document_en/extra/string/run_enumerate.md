# Enumerate periodic runs

`RunEnumerate(s)` returns periodic intervals as `(period,left,right)` with byte-indexed half-open interval [left,right). Candidates sharing an interval are combined using their minimum period, then tuples are sorted lexicographically by period,left,right. This is different from run-length encoding of equal adjacent characters.

Use a **nonempty string without NUL bytes**. Internally, recursion stops at length one and Z algorithm uses NUL as a separator. Empty input is not safely handled. Periods are over bytes, not UTF-8 code points. The minimal example checks simple periodicity; it is not a new all-input oracle certificate.

Divide-and-conquer/Z candidate generation is O(N log N) in scale, plus O(R log R) sorting for R retained candidates. Including string copies and candidate storage, a conservative space bound is O(N log N). `reversed(s)` creates a byte-reversed string in O(N). For matching use KMP/suffix arrays; for equal-value runs use run_length_encoding.

## Minimal example

```nim
import atcoder/extra/string/run_enumerate
doAssert RunEnumerate("aaaa") == @[(1, 0, 4)]
doAssert RunEnumerate("a").len == 0
doAssert reversed("abc") == "cba"
```
