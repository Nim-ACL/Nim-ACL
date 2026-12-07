# CompressedDualFenwickTree2D

事前登録した矩形への加算と任意の一点取得です。builder.registerRectangleで更新矩形の四隅を登録してbuildします。登録していない更新隅は使えません。query点は任意の整数座標で、境界は半開です。矩形和を返すrange版とは異なります。

CommutativeGroupが必要です。P登録点の構築はO(P log²(P+1))以下、領域O(P log(P+1))、更新と取得はO(log²(P+1))です。群演算や係数が高価ならその費用も掛かります。空更新は何もせず、逆転した矩形は契約外。Nim1.6では既存Monoid factoryの非対応が残るため、Nim2の検証と分けます。

## 最小例

> **Nim版・構成による制約** v0.5.3 の検証で Nim 1.6.20 は失敗しました。 Nim 2.2.4／2.2.10（C++／ORC、チェック有効）では実行できました。

```nim
import atcoder/extra/structure/compressed_dual_fenwicktree_2d
import atcoder/extra/monoid/monoid
proc plus(a, b: int64): int64 = a + b
proc zero(): int64 = 0
proc negate(a: int64): int64 = -a
type Sum = CommutativeGroupOf(int64, plus, zero, negate)
var builder = initCompressedDualFenwickTree2DBuilder()
builder.registerRectangle(0, 3, 1, 4)
var tree = builder.build(Sum)
tree.add(0, 3, 1, 4, 5'i64)
doAssert tree.get(2, 2) == 5
doAssert tree.get(3, 2) == 0
```

## 使い分け・検証

[区間クエリの選択ガイド](../../guide/range_queries.html)と`tests/extra/structure/compressed_dual_fenwicktree_2d_contract.nim`を参照してください。既存の正当性結果はsource同一性を確認して再利用し、Library Checkerでの新しいACとは扱いません。

このfactory例のNim1.6は既知のMonoid overload/typedesc非対応のためSKIPし、過去のFAILを保持します。本体・Nim1.6用候補はここでは変更していません。
