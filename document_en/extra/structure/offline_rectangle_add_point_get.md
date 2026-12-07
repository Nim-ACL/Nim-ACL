# Offline rectangle addition and point reads

Register weighted rectangle additions and reads at arbitrary integer coordinates, then process the event stream together. The implementation compresses update corners instead of allocating an entire grid.

## Minimal example

> **Nim version or configuration restriction** The v0.5.3 check failed with Nim 1.6.20. It ran with Nim 2.2.4, 2.2.10 (C++, ORC, checks enabled).

```nim
import atcoder/extra/structure/offline_rectangle_add_point_get
import atcoder/extra/monoid/monoid
proc plus(a,b:int64):int64 = a+b
proc zero():int64 = 0
proc negative(a:int64):int64 = -a
type Add = CommutativeGroupOf(int64,plus,zero,negative)
let initial = @[(xLeft:0,xRight:2,yLower:1,yUpper:4,weight:7'i64)]
var solver=initOfflineRectangleAddPointGet[Add](initial,Add)
let before=solver.addPointQuery(1,2)
solver.addRectangle(1,3,2,5,5'i64)
let after=solver.addPointQuery(1,2)
let outside=solver.addPointQuery(-1,0)
let answer=solver.solve()
doAssert answer[before]==7 and answer[after]==12 and answer[outside]==0
doAssert solver.queryCount()==3 and solver.solve()==answer
```

## Recommended APIs

Pass a sequence of `(xLeft,xRight,yLower,yUpper,weight)` records to `initOfflineRectangleAddPointGet[CG](initialRectangles,CG)`. `addRectangle(xLeft,xRight,yLower,yUpper,weight)` registers an update. `addPointQuery(x,y)` registers a read and returns its ID. `queryCount()` counts reads; `solve()` returns their answers.

Query coordinates need no advance registration. Repeated rectangles accumulate. Lower endpoints are included, upper endpoints excluded. An uncovered point returns the identity. This does not count points or sum a rectangle.

## Shared contracts and ownership

Rectangles are half-open `[xLeft,xRight) × [yLower,yUpper)`, with ordered endpoints on each axis. Initial rectangles are active before every event; later additions and queries follow registration order. Empty updates have no effect. `solve()` returns a new answer sequence indexed by query IDs, without consuming events. It can be repeated, including after more registrations, but recomputes from the beginning.

CG is a commutative group whose `op`, `e` and `inv` represent addition, zero and the additive inverse. Do not confuse this inverse with a Modint's multiplicative reciprocal. Referenced values follow ordinary Nim copy semantics, without a generic independent deep clone.

New Nim 1.6.20 execution of this example is SKIP because of the existing Monoid-module ambiguity. The working examples target Nim 2.2.4/2.2.10, C++/refc/checked. Library implementation is unchanged.

## Complexity and alternatives

Let N count initial rectangles and all events. Solving takes $O(N\log^2(N+2))$ time and $O(N\log(N+2))$ space: corners are registered in CompressedDualFenwickTree2D, with y-coordinates sorted at each x-node. Registration is amortized $O(1)$, and counting queries is $O(1)$. Bounds assume constant-time group operations and copies; every intermediate must fit its type.

Use [CompressedDualFenwickTree2D](compressed_dual_fenwicktree_2d.html) for immediate answers after coordinate registration, or [OfflineRectangleAddRectangleSum](offline_rectangle_add_rectangle_sum.html) for unit-cell rectangle sums. [OfflinePointAddRectangleSum](offline_point_add_rectangle_sum.html) instead performs the opposite point-add/rectangle-query direction. Regression: `tests/extra/structure/offline_rectangle_add_point_get_contract.nim`.
