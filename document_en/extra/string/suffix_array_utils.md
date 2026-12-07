# Suffix-array search wrapper

Wrap ACL suffix arrays with the original string and search bounds. The SuffixArray type name is private; infer it using `initSuffixArray(s)`.

`sa[k]` is the starting byte offset of the lexicographically kth suffix; `sa.size` is the byte length. `lowerBound(t)` returns the first suffix rank not less than t. `lowerUpperBound(t)` returns a half-open rank interval of suffixes starting with t. An empty text has an empty search range.

**Use lowerUpperBound only for a nonempty pattern whose last byte is below 255.** The implementation increments that final character for the upper bound; it does not support general empty-pattern/max-byte bounds. `lt_substr(t,si,ti)` compares s[si..] and t[ti..] lexicographically and needs valid positions.

Construction uses ACL's string suffix-array algorithm and O(N) storage. Comparisons are proportional to pattern length M, giving O((M+1) log(N+1)) searches. Diagnostic `output()` can print O(N²) total bytes. For exact matching use KMP; for fast probabilistic substring comparisons consider Rolling Hash; for custom LCP combinations use `atcoder/string` directly.

## Minimal example

```nim
import atcoder/extra/string/suffix_array_utils
let sa = initSuffixArray("banana")
doAssert sa.size == 6
doAssert sa[0] == 5
doAssert sa.lowerUpperBound("ana") == (1, 3)
for rank in 1 ..< 3:
  doAssert sa[rank] in [1, 3]
```
