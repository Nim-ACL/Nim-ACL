# Sparse 2D Segment Tree

Create nodes on demand in a large fixed grid, then replace points and fold rectangles.

## Minimal example

> **Nim version or configuration restriction** The v0.5.3 check failed with Nim 1.6.20. It ran with Nim 2.2.4, 2.2.10 (C++, ORC, checks enabled).

```nim
import atcoder/extra/structure/sparse_segtree_2d
import atcoder/extra/monoid/monoid
proc plus(a, b: int): int = a + b
proc zero(): int = 0
type Sum = CommutativeMonoidOf(int, plus, zero)
var tree = initSparseSegTree2D(1_000_000, 1_000_000, Sum)
tree[4, 900] = 7
tree[8, 900] = 2
doAssert tree.prod(0, 10, 800, 1000) == 9
doAssert tree[4, 901] == 0
doAssert tree.allProd() == 9
```

## Recommended API

Fix nonnegative dimensions with `initSparseSegTree2D(height,width,CM)`. Use `set(row,col,x)`, `get(row,col)`, `tree[row,col]`, assignment, `prod(rowBegin,rowEnd,colBegin,colEnd)`, `allProd()`, `height` and `width`. Points need not be registered ahead of time, and an untouched point contains the identity.

## Coordinates and preconditions

Dimensions follow (height,width), points (row,col), and rectangles `[rowBegin,rowEnd) × [colBegin,colEnd)`. CM must be a commutative monoid; the compiler does not prove the algebraic laws.

Explicit checks raise ValueError for negative dimensions and IndexDefect for invalid points or unordered/out-of-domain rectangles. A zero dimension permits construction and empty-rectangle queries but no valid point access. Empty rectangles return the identity. The API does not resize an existing grid. Payload arithmetic must fit its own numeric types.

## Storage and current copying cost

Construction is O(1), and reads do not add tree nodes. An update walks a row path and column paths, with O(log(H+1) log(W+1)) structural visits/new nodes. After K updates, node storage is bounded by O(K log(H+1) log(W+1)), sharing repeated paths.

**Do not assume unconditional logarithmic operation time for the current implementation.** The internal readPayload returns a column arena by value, which can copy its entire sequence. A counted payload on Nim 2.2.4/2.2.10, C++ refc checked, observes 12/23/132 payload copies for allProd and get after inserting 1/8/64 points. The generated C++ also contains the sequence-copy loop. This deterministic diagnostic is not formal timing or RSS certification.

Add the cost of copying each visited row node's column arena to the tree traversal. In particular, allProd currently passes through a copy of the root column arena and is not guaranteed O(1). Check this cost for large online workloads; consider coordinate compression when update points are known. Removing these copies is a separate candidate task that must preserve API, ownership and exception behavior.

## Alternatives and verification

Use [DenseSegTree2D](dense_segtree_2d.html) for a dense grid and [CompressedSegTree2D](compressed_segtree_2d.html) for pre-registered sparse points. See the [range-query guide](../../guide/range_queries.html). Assignment is not a persistent-snapshot API; references inside payloads keep normal Nim sharing semantics.

The repository contract is `tests/extra/structure/sparse_segtree_2d_contract.nim`, and implementation is `src/atcoder/extra/structure/sparse_segtree_2d.nim`. `debugOuterNodeCount` and `debugTotalInnerNodeCount` are available only with `-d:naclSparseSegTree2DContract` for testing.

Nim 1.6.20 has an inherited import ambiguity in the Monoid dependency. Distinguish it from the passing example on Nim 2.2.4/2.2.10.
