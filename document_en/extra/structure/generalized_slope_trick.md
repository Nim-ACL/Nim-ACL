# Managing convex piecewise-linear functions (Generalized Slope Trick)

This legacy implementation stores breakpoints in a splay tree. It was designed to add absolute-value or one-sided terms, shift the argument and take a sliding minimum. The module currently fails to compile on Nim 1.6.20, 2.2.4 and 2.2.10 because its type arguments no longer match `SplayTreeNode`.

## Supported alternative

For the minimum value and interval of minimizers, use the two-heap [Slope Trick](slope_trick.html). The example represents |x−2|+|x−6|.

```nim
import atcoder/extra/structure/slope_trick
var f = initSlopeTrick[int]()
f.add_abs(2)
f.add_abs(6)
let minimum = f.query()
doAssert minimum.min_f == 4
doAssert minimum.lx == 2 and minimum.rx == 6
```

`add_abs` takes O(log n) time and `query` takes O(1), where n is the number of stored breakpoints. Keep coordinates and costs within the integer type. Check the behavior and cost separately when replacing the legacy `get` or `merge`.
