# SparseDualFenwickTree2D

巨大な固定格子の矩形加算と一点取得を、差分面と疎なFenwick節点で処理します。構築は(height,width)、点は(row,col)、更新は半開矩形の(rowBegin,rowEnd,colBegin,colEnd,delta)です。矩形和を返す構造ではありません。

Tのdefaultが零元で、加減算が可換群に対応する必要があります。非負のサイズ、有効な添字、順序付きの端点を使ってください。更新で四隅の差分を登録し、get/[]でprefixを復元します。構築はO(1)、操作は期待O(log(H+1)log(W+1))、領域は触れた内部節点数です。読取りだけでは節点を作りません。事前にquery点を登録するcompressed dual型とは格納契約が異なります。

## 最小例

```nim
import atcoder/extra/structure/sparse_dual_fenwicktree_2d
var tree = initSparseDualFenwickTree2D[int64](3, 4)
tree.add(0, 2, 1, 4, 5'i64)
doAssert tree.get(1, 2) == 5
doAssert tree.get(2, 2) == 0
```

## 使い分け・検証

[区間クエリの選択ガイド](../../guide/range_queries.html)と`tests/extra/structure/sparse_dual_fenwicktree_2d_contract.nim`を参照してください。既存の正当性結果はsource同一性を確認して再利用し、Library Checkerでの新しいACとは扱いません。
