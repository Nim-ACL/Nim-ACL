# Slope Trick

Maintain a convex piecewise-linear function through hinge additions, minimum queries and interval minimization.

## Minimal example

```nim
import atcoder/extra/structure/slope_trick
var cost = initSlopeTrick[int64]()
for a in [1'i64, 4, 9]: cost.add_abs(a)
let best = cost.query()
doAssert best.min_f == 8 and best.lx == 4 and best.rx == 4
cost.shift(2, 5)
cost.add_all(3)
doAssert cost.query().min_f == 11
doAssert cost.query().lx == 6 and cost.query().rx == 9
var evaluation = cost
doAssert evaluation.get(6) == 11
doAssert cost.len == 6 # get consumes evaluation's breakpoints, not cost's.
```

## Recommended API and function semantics

`initSlopeTrick[int64]()` starts at f(x)=0. Add |x-a| with `add_abs(a)`, max(a-x,0) with `add_a_minus_x(a)`, max(x-a,0) with `add_x_minus_a(a)`, and a constant with `add_all(c)`. `query()` returns Query.min_f and the minimizing interval endpoints lx/rx. Unbounded ends use finite sentinels ±(T.high div 3); do not use them as ordinary arithmetic infinities.

`shift(a)` means f_new(x)=f_old(x-a). With a<=b, `shift(a,b)` means min f_old(y) for x-b<=y<=x-a. `clear_right()` takes the minimum over y<=x, and `clear_left()` over y>=x. The names describe the removed slope side.

## Destructive evaluation and ownership

**get(x) consumes all breakpoints.** It is not a read-only evaluation. Copy the value first, as in the example, to retain the original function. Copying costs space/time proportional to the retained breakpoints.

`left.merge(right)` builds the sum in left and consumes right's heaps. The implementation swaps sides when necessary to move the smaller heap set. Do not expect right to retain its previous function, or pass the same/overlapping object as both arguments. Exported push_L/pop_L and related helpers expose low-level heap operations; arbitrary use can violate the representation invariants.

## Preconditions and complexity

The constructor uses T.high and integer div. The example uses signed int64; arbitrary floating-point or coefficient-ring support is not implied. Keep coordinates and accumulated shifts well inside the sentinels, and ensure all negations, differences and accumulated costs fit T.

For M stored breakpoints, query/add_all/shift/len take O(1), and adding a hinge/absolute value takes O(log(M+1)). Get and clear actually pop heaps: consuming k items takes O(k log(M+1)). Merging moves the smaller k items in O(k log(M+k+1)). Storage is O(M); len is the combined breakpoint count, not an input-array length.

## Applications, alternatives and verification

Use it for convex dynamic programs that alternate movement-window minimization and absolute costs. Convex Hull Trick and Li Chao Tree maintain different operations on lines. Compare [Generalized Slope Trick](generalized_slope_trick.html) when weighted slope operations are essential.

The minimal example and a small integer-grid DP oracle run on Nim 1.6.20/2.2.4/2.2.10. The existing merge regression is `tests/test_extra_slope_trick_merge.nim`. These do not prove overflow safety for arbitrary large coordinates or every problem-specific transition.
