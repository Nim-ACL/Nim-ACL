# SparseFenwickTree2D

Maintain point additions and rectangle sums on a fixed height×width grid. **Construction is (height,width); point indices are (row,col).** Earlier dense documentation's (width,height)/(x,y) wording is corrected to match the implementation.

`add(row,col,delta)` adds at a point. `prefixSum(rowEnd,colEnd)` folds [0,rowEnd)×[0,colEnd); `sum(rowBegin,rowEnd,colBegin,colEnd)` folds a half-open rectangle. `get` / `[]` read one point and `allSum` reads the whole grid. Sizes must be nonnegative, points in bounds, and rectangle endpoints ordered. The default value of T must be the additive identity and + / - must implement an abelian group. Initialization/queries do not automatically call a custom zero routine.

Touched internal nodes are stored in a hash table. Construction is O(1), updates/queries expected O(log(H+1)log(W+1)), and K additions store at most O(min(HW,K log(H+1)log(W+1))) nodes. Reads add no nodes. A sparse logical grid differs from coordinate compression with preregistered points.

## Minimal example

```nim
import atcoder/extra/structure/sparse_fenwicktree_2d
var tree = initSparseFenwickTree2D[int64](2, 3)
tree.add(1, 2, 7'i64)
doAssert tree.height == 2 and tree.width == 3
doAssert tree.sum(0, 2, 1, 3) == 7
doAssert tree.get(1, 2) == 7
doAssert tree.allSum == 7
```

## Selection and verification

See the [range-query guide](../../guide/range_queries.html) and `tests/extra/structure/sparse_fenwicktree_2d_contract.nim`. Existing correctness evidence is reused only with source identity; it is not a new Library Checker AC claim.
