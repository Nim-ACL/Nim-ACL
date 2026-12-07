# Two-dimensional point counts and order statistics

For a static set of integer-coordinate points, count records in a rectangle or select the k-th y-coordinate in an x-strip. Duplicate points count separately. This is not a weighted-sum interface.

## Minimal example

```nim
import atcoder/extra/structure/static_wavelet_matrix_2d
let points = @[(x:1,y:2),(x:1,y:2),(x:3,y: -4)]
let table=initStaticWaveletMatrix2D(points)
doAssert table.pointCount()==3
doAssert table.rangeFreq(0,3,0,4)==2
doAssert table.kthSmallest(0,4,0)== -4
# k is zero-based; selection uses only the x interval.
doAssert table.kthLargest(0,4,1)==2
let empty=initStaticWaveletMatrix2D(newSeq[tuple[x:int,y:int]]())
doAssert empty.pointCount()==0 and empty.rangeFreq(-10,10,-10,10)==0
```

## Recommended APIs

| API | Meaning |
| --- | --- |
| `initStaticWaveletMatrix2D(points)` | Build from an openArray of `(x:int,y:int)` |
| `pointCount()` | Number of records, including duplicates |
| `rangeFreq(xBegin,xEnd,yBegin,yEnd)` | Count a half-open rectangle |
| `kthSmallest(xBegin,xEnd,k)` | Zero-based k-th smallest y in an x-strip |
| `kthLargest(xBegin,xEnd,k)` | Zero-based k-th largest y in that strip |

Require `0 <= k <` the number of points in the x-strip. The order-statistic APIs do not take a y-filter. Both coordinate intervals are lower-inclusive and upper-exclusive, with ordered endpoints. Empty point sets can be counted, but selecting from an empty strip is invalid. Negative coordinates are supported through compression. There are no insertion, deletion or update APIs.

## Implementation and complexity

The structure stores points ordered by x and a CompressedWaveletMatrix of y-values. Its rank bit count B is currently `sizeof(int)*8-1`. Construction takes $O(N\log(N+2)+BN)$ time, space is bounded by $O(B(N+1))$, and counting or selecting takes $O(\log(N+2)+B)$ time. Bit vectors are block-packed; B is not a public configuration argument of this API. `pointCount()` is $O(1)$. Sorting operates on copied points and does not change the input sequence.

## Choosing a library and validation

Use [StaticRectangleSum](static_rectangle_sum.html) for weighted sums, a two-dimensional prefix sum for a dense static grid, or [WaveletMatrix](wavelet_matrix.html) for one-dimensional sequence order statistics. Keep the x-strip and the y-rank distinct.

Related regression: `tests/extra/structure/static_wavelet_matrix_2d_contract.nim`. The minimal example checks duplicate records, negative coordinates and an empty set. Existing larger oracle results are reused only under matching sources and conditions; the example does not re-certify every configuration.
