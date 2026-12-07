# 区間の上限・下限・加算と和（Segment Tree Beats）

区間の各要素を指定値以下または以上にそろえる更新、一定値の加算、区間和を扱います。例えば `chmin(range, x)` は x を超えた要素だけを x に変えます。

## 最小例

```nim
import atcoder/extra/structure/range_chmin_chmax_add_range_sum

var tree = initRangeChminChmaxAddRangeSum[int](@[2, 7, 1, 6])
tree.chmin(0 ..< 4, 5)
tree.chmax(0 ..< 3, 3)
tree.add(1 ..< 4, -1)
doAssert tree[0 ..< 4] == 13
doAssert tree[1 ..< 3] == 6
```

## 使い方と前提

`initRangeChminChmaxAddRangeSum[int](values)` を使い、`chmin`・`chmax`・`add` と `tree[l ..< r]` で更新・取得します。添字は0始まりです。区間は `l ..< r` と書くと右端を除外できます。符号付き整数を使い、集約値・積・累積の加算を型の範囲内に収めてください。内部の番兵 `INF` と実値・更新境界が重ならないようにします。

構築と領域は O(n) です。更新は最大値・最小値とその個数から区間全体を更新できる場合に終了し、条件を満たさない場合は子区間へ降ります。従って1回の更新を最悪 O(log n) とみなせません。上下限を使わず区間加算・区間和だけなら [Lazy Segment Tree](../../lazysegtree.html) で足ります。

練習問題は [Range Chmin Chmax Add Range Sum](https://judge.yosupo.jp/problem/range_chmin_chmax_add_range_sum) です。
