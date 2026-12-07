# SparseRangeFenwickTree2D

Rectangle addition, rectangle sum and point access on a fixed grid. Construct with (height,width). Rectangle arguments (rowBegin,rowEnd,colBegin,colEnd) represent [rowBegin,rowEnd)×[colBegin,colEnd). Empty updates do nothing and empty sums return T(0); reversed endpoints are invalid.

T needs zero, addition/subtraction and integer scaling by coordinates. Indices and coefficient intermediates must fit. Four Fenwick trees give O(log(H+1)log(W+1)) coefficient-operation updates/queries.

The sparse variant uses four hash tables, O(1) construction and expected logarithmic operations. Reads allocate no nodes; K updates use O(min(HW,K log(H+1)log(W+1))) internal nodes.

Dense/sparse variants share templates for corner coefficients, prefix formulas and checks only. Storage, construction, node movement and public types remain separate; this is not an added runtime wrapper or work buffer.

## Minimal example

```nim
import atcoder/extra/structure/sparse_range_fenwicktree_2d
var tree = initSparseRangeFenwickTree2D[int64](2, 3)
tree.add(0, 2, 1, 3, 4'i64)
doAssert tree.sum(0, 2, 0, 3) == 16
doAssert tree.get(1, 2) == 4
```

## Selection and verification

See the [range-query guide](../../guide/range_queries.html) and `tests/extra/structure/sparse_range_fenwicktree_2d_contract.nim`. Existing correctness evidence is reused only with source identity; it is not a new Library Checker AC claim.
