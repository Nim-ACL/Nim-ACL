# Offline rectangle addition and unit-cell sums

Apply additions to integer lattice unit cells and sum their values in query rectangles. This covers all integer-coordinate cells, rather than only a registered point set.

## Working finite-group example

This uses the additive group modulo10^9+7. Keep weights and operation results within `0..<Modulus`. `negative` is the additive inverse, not a reciprocal.

> **Nim version or configuration restriction** The v0.5.3 check failed with Nim 1.6.20. It ran with Nim 2.2.4, 2.2.10 (C++, ORC, checks enabled).

```nim
import atcoder/extra/structure/offline_rectangle_add_rectangle_sum
import atcoder/extra/monoid/monoid
const Modulus=1_000_000_007'u64
proc plus(a,b:uint64):uint64 =
  let value=a+b
  if value>=Modulus:value-Modulus else:value
proc zero():uint64 = 0'u64
proc negative(a:uint64):uint64 = (if a==0:0'u64 else:Modulus-a)
type Add=CommutativeGroupOf(uint64,plus,zero,negative)
let initial = @[(xLeft:0,xRight:2,yLower:1,yUpper:4,weight:7'u64)]
var solver=initOfflineRectangleAddRectangleSum[Add](initial,Add)
let before=solver.addRectangleQuery(0,3,0,5)
solver.addRectangle(1,3,2,5,5'u64)
let after=solver.addRectangleQuery(0,3,0,5)
let empty=solver.addRectangleQuery(0,0,0,5)
let answer=solver.solve()
doAssert answer[before]==42'u64 and answer[after]==72'u64 and answer[empty]==0'u64
doAssert solver.queryCount()==3 and solver.solve()==answer
```

## Recommended APIs

Use `initOfflineRectangleAddRectangleSum[CG](initialRectangles,CG)`, `addRectangle(xLeft,xRight,yLower,yUpper,weight)`, `addRectangleQuery(xLeft,xRight,yLower,yUpper)`, `queryCount()` and `solve()`. Queries return answer IDs. The first rectangle in the example covers six cells of weight7, totaling42. An empty query returns the identity.

## Shared contracts and ownership

Rectangles are half-open `[xLeft,xRight) × [yLower,yUpper)`, with ordered endpoints on each axis. Initial rectangles are active before every event; later additions and queries follow registration order. Empty updates have no effect. `solve()` returns a new answer sequence indexed by query IDs, without consuming events. It can be repeated, including after more registrations, but recomputes from the beginning.

CG is a commutative group whose `op`, `e` and `inv` represent addition, zero and the additive inverse. Do not confuse this inverse with a Modint's multiplicative reciprocal. Referenced values follow ordinary Nim copy semantics, without a generic independent deep clone.

New Nim 1.6.20 execution of this example is SKIP because of the existing Monoid-module ambiguity. The working examples target Nim 2.2.4/2.2.10, C++/refc/checked. Library implementation is unchanged.

## Integer and compiler limitations

Internally, signed coordinates map to order-preserving uint ranks, then coefficients are scaled by repeated addition. Even coordinates near zero have ranks near2^(bit width−1). **A representable final int64 answer is insufficient.** A checked run with small coordinates, weight7 and answer42 overflows during int64 coefficient calculation. Use a group capable of representing every required intermediate. Disabling checks and relying on signed overflow is not recommended.

A minimal `CommutativeGroupOf(modint998244353,...)` example with this nested coefficient type also produced a compiler SIGSEGV on Nim 2.2.4/2.2.10. This is not a claim that all Modint uses fail, and that example is not counted as PASS. The primitive uint64 group above, matching the existing regression's representation, executes successfully. Compiler source is unchanged.

## Complexity and alternatives

Let N count initial rectangles and all events, and B be the uint bit width. Natural-number scaling takes at most B steps. The total bound is $O(N\log^2(N+2)+NB)$ group operations and $O(N\log(N+2))$ space. B is fixed for a fixed-width target. Include value-operation and copying costs. Four-corner coefficients are processed by [OfflinePointAddRectangleSum](offline_point_add_rectangle_sum.html); no new ring or field interface is required.

For point reads alone use [OfflineRectangleAddPointGet](offline_rectangle_add_point_get.html); for a static weighted point set use [StaticRectangleSum](static_rectangle_sum.html). Regression: `tests/extra/structure/offline_rectangle_add_rectangle_sum_contract.nim`. Its larger oracle and this small working example are separate validation scopes.
