# 凸区分線形関数の管理（Generalized Slope Trick）

折れ曲がり点をsplay treeで保持する旧実装です。絶対値や片側の傾きを加え、横方向の移動や区間最小化を行う設計です。現行の `SplayTreeNode` と型引数が合わず、Nim 1.6.20／2.2.4／2.2.10でこのモジュールのコンパイルに失敗します。

## 現行の使い方

最小値と最小化区間を求めるなら、2つのヒープを使う [Slope Trick](slope_trick.html) を利用できます。次の例では |x−2|+|x−6| を表します。

```nim
import atcoder/extra/structure/slope_trick
var f = initSlopeTrick[int]()
f.add_abs(2)
f.add_abs(6)
let minimum = f.query()
doAssert minimum.min_f == 4
doAssert minimum.lx == 2 and minimum.rx == 6
```

`add_abs` は1回 O(log n)、`query` は O(1) です。n は保持する折れ曲がり点の数で、整数型の範囲内で費用と座標を扱ってください。旧実装の `get`・`merge` を置き換える場合は、挙動や計算量を個別に確認してください。
