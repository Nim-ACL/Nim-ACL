# Managing convex piecewise-linear functions (Generalized Slope Trick)

This legacy implementation stores breakpoints in a splay tree. It was designed to add absolute-value or one-sided terms, shift the argument and take a sliding minimum. The historical type-argument mismatch is repaired in the Slope Trick wrapper. Its targeted query tests pass on Nim 1.6.20, 2.2.4 and 2.2.10.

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

### Query arithmetic

For signed integer coordinates, get combines the minimum, the selected subtree sums and the products of the query coordinate and subtree weights in a wider type. Its result retains the signed input type. If the final value is outside that type it raises OverflowDefect. Equal breakpoints can be added repeatedly to express integer weights. As before, get can reorganize the splay nodes. The stored subtree sums and lazy shifts must remain representable during updates and during the query's tree rearrangements. The query cannot recover aggregates or tags that have already overflowed. Merging nonempty trees, especially when roots share nodes, remains unqualified. This change has a constant arithmetic cost per visited subtree and retains the existing tree operations.
