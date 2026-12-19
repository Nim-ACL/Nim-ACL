# 凸区分線形関数の管理（Generalized Slope Trick）

折れ曲がり点をsplay treeで保持する旧実装です。絶対値や片側の傾きを加え、横方向の移動や区間最小化を行う設計です。Slope Trick側で旧型引数を現行のSplayに合わせました。Nim 1.6.20／2.2.4／2.2.10で対象の照会回帰に通過しています。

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

### getの演算範囲

符号付き整数のgetでは、最小値、選択した部分木和、照会座標と折れ点重みの積を広い型で合成します。返り値は元の符号付き型です。最終値がその範囲外ならOverflowDefectを返します。同じ座標への繰り返しの追加は整数重みを表せます。getは従来どおり内部splayノードを再配置することがあります。更新中および照会の木の再配置中も、部分木和と遅延シフトは従来の型に収まる必要があります。すでにあふれた保持値を照会で復元することはできません。非空木のmerge、とくに共有ノードのある入力は引き続き未検証です。各部分木の照会にかかる演算は定数個で、木の操作は維持しています。
