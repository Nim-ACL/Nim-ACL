# Range caps, floors, additions and sums (Segment Tree Beats)

Cap or floor every value in a range, add a constant, and query a range sum. For example, `chmin(range, x)` reduces only the values above x.

## Minimal example

```nim
import atcoder/extra/structure/range_chmin_chmax_add_range_sum

var tree = initRangeChminChmaxAddRangeSum[int](@[2, 7, 1, 6])
tree.chmin(0 ..< 4, 5)
tree.chmax(0 ..< 3, 3)
tree.add(1 ..< 4, -1)
doAssert tree[0 ..< 4] == 13
doAssert tree[1 ..< 3] == 6
```

## Usage and requirements

Build with `initRangeChminChmaxAddRangeSum[int](values)`. Use `chmin`, `chmax` and `add` to update the range, and `tree[l ..< r]` to query a sum. Indices are zero-based and `l ..< r` excludes the right endpoint. Use signed integers and keep products, sums and accumulated additions within range. Keep real values and update bounds distinct from the internal sentinel `INF`.

Construction and storage are O(n). An update can finish at an internal node when its extrema and counts determine the result. Otherwise it descends to its children, so a single update has no worst-case O(log n) guarantee. For just range additions and sums, use a [Lazy Segment Tree](../../lazysegtree.html).

Practice with [Range Chmin Chmax Add Range Sum](https://judge.yosupo.jp/problem/range_chmin_chmax_add_range_sum).
