# Integer predicate binary search

Find the first or last true integer for a monotone predicate on a closed interval.

## Minimal runnable example

```nim
import atcoder/extra/other/binary_search
proc atLeastThree(x: int): bool = x >= 3
proc atMostThree(x: int): bool = x <= 3
doAssert atLeastThree.minLeft(-10 .. 10) == 3
doAssert atMostThree.maxRight(-10 .. 10) == 3
```

## Requirements and alternatives

Use false-to-true predicates with `minLeft` and true-to-false predicates with `maxRight`. Keep the interval width and outside sentinels (lower minus one or upper plus one) representable as `int`. The result for an absent true value is the outside sentinel. The search takes O(log(N+1)) evaluations and O(1) extra space. [Floating-point search](binary_search_float.html)
