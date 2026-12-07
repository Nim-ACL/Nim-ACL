# Legacy Knuth–Morris–Pratt entry point

Find every occurrence of a nonempty pattern, including overlapping matches. The scanner is shared with [kmp](kmp.html); this module preserves its old import, function name and argument order.

## Minimal example

```nim
import atcoder/extra/string/knuth_morris_pratt
doAssert KnuthMorrisPratt("ababa", "aba") == @[0, 2]
```

`KnuthMorrisPratt(t,p)` takes **text first, pattern second**. Returned positions are zero-based byte offsets. An empty text returns an empty sequence, including the legacy empty/empty case. A nonempty text requires a nonempty pattern.

For text length n, pattern length m and k matches, cost is O(n+m) time and O(m+k) space. New code or repeated searches with one pattern should use `initKMP(p)` and its `findAll`, `findFirst`, `countMatches`, or `contains` operations. The old function does not introduce a second matching implementation.
