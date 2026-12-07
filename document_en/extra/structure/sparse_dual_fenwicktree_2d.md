# SparseDualFenwickTree2D

Use a sparse Fenwick difference surface for rectangle additions and point queries on a huge fixed grid. Construct with (height,width), index points as (row,col), and update using half-open (rowBegin,rowEnd,colBegin,colEnd,delta). This does not provide rectangle sums.

The default T value must be zero and addition/subtraction an abelian group. Use nonnegative sizes, valid points and ordered endpoints. Updates add corner differences; get/[] reconstruct a prefix. Construction is O(1), operations expected O(log(H+1)log(W+1)), and space proportional to touched internal nodes. Reads do not create nodes. Its storage contract differs from compressed dual structures that preregister query points.

## Minimal example

```nim
import atcoder/extra/structure/sparse_dual_fenwicktree_2d
var tree = initSparseDualFenwickTree2D[int64](3, 4)
tree.add(0, 2, 1, 4, 5'i64)
doAssert tree.get(1, 2) == 5
doAssert tree.get(2, 2) == 0
```

## Selection and verification

See the [range-query guide](../../guide/range_queries.html) and `tests/extra/structure/sparse_dual_fenwicktree_2d_contract.nim`. Existing correctness evidence is reused only with source identity; it is not a new Library Checker AC claim.
