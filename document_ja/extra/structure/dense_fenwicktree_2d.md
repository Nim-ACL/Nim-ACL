# DenseFenwickTree2D

固定したheight×widthの格子に一点加算を行い、矩形和を取得します。**構築は(height,width)、点は(row,col)**の順です。以前のdense参照にあった(width,height)/(x,y)の記載を実装へ合わせて訂正しています。

`add(row,col,delta)`は加算、`prefixSum(rowEnd,colEnd)`は[0,rowEnd)×[0,colEnd)、`sum(rowBegin,rowEnd,colBegin,colEnd)`は半開矩形、`get`/`[]`は一点、`allSum`は全格子の和です。範囲を逆転しないでください。大きさは非負、有効な点は0≤row<height、0≤col<widthです。Tのdefault値が加法の零元で、+と-が可換群を表すことが前提です。読取りや初期化が勝手にT独自のzero関数を呼ぶわけではありません。

密な配列を確保し、初期化・領域はO((H+1)(W+1))です。点加算・各和はO(log(H+1)log(W+1))（零幅の空照会は定数時間）。H+1/W+1の計算と確保が可能なサイズが必要です。

## 最小例

```nim
import atcoder/extra/structure/dense_fenwicktree_2d
var tree = initDenseFenwickTree2D[int64](2, 3)
tree.add(1, 2, 7'i64)
doAssert tree.height == 2 and tree.width == 3
doAssert tree.sum(0, 2, 1, 3) == 7
doAssert tree.get(1, 2) == 7
doAssert tree.allSum == 7
```

## 使い分け・検証

[区間クエリの選択ガイド](../../guide/range_queries.html)と`tests/extra/structure/dense_fenwicktree_2d_contract.nim`を参照してください。既存の正当性結果はsource同一性を確認して再利用し、Library Checkerでの新しいACとは扱いません。
