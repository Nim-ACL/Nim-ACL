# Floor quotient ranges

`floorQuotientRanges(n)` yields `(first, last, quotient)` with inclusive endpoints. Each interval is maximal and every positive denominator from 1 through `n` is included once, in ascending order. The input is a nonnegative integer. Zero yields an empty iteration. All three fields have the input integer type.

For an interval beginning at `first`, set `q = n div first`. Its last denominator is `n div q`, since the quotient is monotone and a denominator yields at least `q` exactly when it is at most `n div q`. The final interval stops before incrementing the maximum value of the input type. The iterator takes O(√n) time and O(1) auxiliary space.

```nim
import atcoder/extra/math/floor_quotient_ranges

var total = 0'u64
for (first, last, q) in floorQuotientRanges(10'u64):
  total += (last - first + 1) * q
doAssert total == 27
```

The caller chooses a sufficient type for any weighted sum of the intervals.
