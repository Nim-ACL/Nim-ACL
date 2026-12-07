# Offline point addition and rectangle sums

Register point-weight additions and rectangle queries, then evaluate the stream together. A query sees the initial points and only the additions registered before it.

## Minimal example

```nim
import atcoder/extra/structure/offline_point_add_rectangle_sum
type Ops = object
proc zero(_:typedesc[Ops]):int64 = 0
proc add(_:typedesc[Ops],a,b:int64):int64 = a+b
proc sub(_:typedesc[Ops],a,b:int64):int64 = a-b
let initial = @[(x:1,y:2,weight:7'i64)]
var solver=initOfflinePointAddRectangleSum[int64,Ops](initial,Ops)
let before=solver.addRectangleQuery(0,3,0,4)
solver.addPoint(2,2,5'i64)
let after=solver.addRectangleQuery(0,3,0,4)
let empty=solver.addRectangleQuery(1,1,0,4)
let answers=solver.solve()
doAssert answers[before]==7 and answers[after]==12
doAssert answers[empty]==0 and solver.queryCount()==3
doAssert solver.solve()==answers
```

## Recommended APIs

| Operation | API |
| --- | --- |
| Initial points | `initOfflinePointAddRectangleSum[S,Ops](points, Ops)` |
| Add point weight | `solver.addPoint(x, y, weight)` |
| Register rectangle query and obtain its answer ID | `solver.addRectangleQuery(xBegin, xEnd, yBegin, yEnd)` |
| Number of queries | `solver.queryCount()` |
| Compute answers | `solver.solve()` |

Initial points are `(x:int,y:int,weight:S)` records. Additions at duplicate coordinates accumulate. Rectangles are half-open `[xBegin,xEnd) × [yBegin,yEnd)`; an empty rectangle returns the identity. Reversed endpoints are invalid. Coordinates are integers, and query boundaries need not occur among the points.

## Algebra and ownership

Define caller-visible `zero(Ops)`, `add(Ops,a,b)` and `sub(Ops,a,b)` as a commutative group's zero, addition and subtraction. All intermediate values must fit `S`. A min/max-only monoid cannot supply the subtraction used by rectangle inclusion–exclusion.

`solve()` returns a new answer sequence in query-registration order without changing the event stream. It can be repeated, including after registering more events, but recomputes from the beginning each time. This is not a generic deep-copy API: values containing references follow the ordinary copy behavior of `S`.

## Complexity

Let N be the number of initial points plus all registered operations. `solve()` takes $O(N\log^2(N+2))$ time and $O(N\log(N+2))$ space. Update y-coordinates are stored in multiple Fenwick nodes and sorted within each node; a blanket linear auxiliary-space bound does not describe this implementation. Event registration is amortized $O(1)$, and `queryCount()` is $O(1)$. These bounds treat group operations and value copies as constant-time; include their costs for larger types.

## Choosing a library

Without updates, [StaticRectangleSum](static_rectangle_sum.html) gives faster post-build queries. Use [CompressedFenwickTree2D](compressed_fenwicktree_2d.html) when update coordinates can be registered first but answers are needed during processing. Rectangle updates instead use [OfflineRectangleAddPointGet](offline_rectangle_add_point_get.html) or [OfflineRectangleAddRectangleSum](offline_rectangle_add_rectangle_sum.html).

Related practice: [Library Checker Point Add Rectangle Sum](https://judge.yosupo.jp/problem/point_add_rectangle_sum). Contract tests live in `tests/extra/structure/offline_point_add_rectangle_sum_contract.nim`. Local example execution and an online judge AC are separate qualifications.
