# DenseRangeFenwickTree2D

固定格子の矩形加算・矩形和・一点取得です。構築は(height,width)、矩形は(rowBegin,rowEnd,colBegin,colEnd)で、[rowBegin,rowEnd)×[colBegin,colEnd)を表します。空矩形の更新は何もせず、空矩形の和はT(0)。逆転した範囲は契約外です。

Tには零、加減算、座標による整数倍が必要です。中間の係数演算・添字を表現可能にしてください。4本のFenwickを使い、矩形更新/照会はO(log(H+1)log(W+1))の係数演算です。

密な版はO((H+1)(W+1))の構築・領域です。

dense/sparseは内部の四隅係数・prefix式・検査だけを共通templateから展開します。格納法、構築、節点移動、公開型は独立です。追加の実行時ラッパーや作業bufferへ置き換えていません。

## 最小例

```nim
import atcoder/extra/structure/dense_range_fenwicktree_2d
var tree = initDenseRangeFenwickTree2D[int64](2, 3)
tree.add(0, 2, 1, 3, 4'i64)
doAssert tree.sum(0, 2, 0, 3) == 16
doAssert tree.get(1, 2) == 4
```

## 使い分け・検証

[区間クエリの選択ガイド](../../guide/range_queries.html)と`tests/extra/structure/dense_range_fenwicktree_2d_contract.nim`を参照してください。既存の正当性結果はsource同一性を確認して再利用し、Library Checkerでの新しいACとは扱いません。
