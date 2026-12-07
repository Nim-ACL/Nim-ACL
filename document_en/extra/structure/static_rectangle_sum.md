# Static weighted-point rectangle sums

Build weighted points once, then sum their weights inside query rectangles. This stores a coordinate-based point set rather than a dense two-dimensional grid.

## Minimal example

```nim
import atcoder/extra/structure/static_rectangle_sum
type Ops = object
proc zero(_:typedesc[Ops]):int64 = 0
proc add(_:typedesc[Ops],a,b:int64):int64 = a+b
proc sub(_:typedesc[Ops],a,b:int64):int64 = a-b
let points = @[(x:1,y:2,weight:7'i64),(x:1,y:2,weight:3'i64),
               (x:3,y:4,weight: -2'i64)]
let table=initStaticRectangleSum[int64,Ops](points,Ops)
doAssert table.pointCount()==3 and table.allSum()==8
doAssert table.sum(0,3,0,4)==10
doAssert table.sum(0,4,0,5)==8
doAssert table.sum(1,1,0,5)==0
```

## Recommended APIs and contracts

Pass `(x:int,y:int,weight:S)` records to `initStaticRectangleSum[S,Ops](points,Ops)`. `pointCount()` counts records including duplicates; `allSum()` returns their total weight. `sum(xBegin,xEnd,yBegin,yEnd)` sums the half-open rectangle `[xBegin,xEnd) × [yBegin,yEnd)`. Duplicate coordinates contribute separately, and negative weights are allowed when supported by the group operations.

Define a commutative group through `zero(Ops)`, `add(Ops,a,b)` and `sub(Ops,a,b)`. Empty point sets are valid, and empty or unoccupied rectangles return zero. Endpoints must be ordered, and arithmetic and indices must fit their types. The upper endpoint is excluded: never compute `int.high+1` to include a point at `int.high`. Use `allSum()` when the total over all records is needed.

## Complexity and representation

For N points, construction takes $O(N\log(N+2))$ time and space; a rectangle query takes $O(\log(N+2))$ time. `pointCount()` and `allSum()` are $O(1)$. The structure builds persistent segment-tree roots for x-prefixes and subtracts two prefix aggregates. Bounds assume constant-time group operations and value copies. There is no post-build point or weight update API. Sorting uses a copy of the input records; references inside `S` follow ordinary copy semantics.

## Choosing a library

For updates, use [OfflinePointAddRectangleSum](offline_point_add_rectangle_sum.html) or [CompressedFenwickTree2D](compressed_fenwicktree_2d.html). For unweighted counts and y-order statistics in an x-strip, use [StaticWaveletMatrix2D](static_wavelet_matrix_2d.html). A two-dimensional prefix sum is simpler for a dense static grid.

Practice: [Library Checker Rectangle Sum](https://judge.yosupo.jp/problem/rectangle_sum). Contract tests: `tests/extra/structure/static_rectangle_sum_contract.nim`. The minimal example is checked with the three compiler versions using C++/refc/checked.
