# CompressedRangeFenwickTree2D

矩形加算・矩形和を4本の座標圧縮Fenwickで処理します。構築時には**更新で使う全ての四隅**を登録します。点は(x,y)、更新/照会は(xBegin,xEnd,yBegin,yEnd)の半開矩形です。単なる重み付き点集合の和ではなく、矩形内の単位格子ごとに加算する意味です。

CommutativeGroupの零元・演算・逆元を使います。座標倍は群演算のdoublingで行うため、Tへ直接の乗算演算を要求するAPIではありません。固定整数幅を単位コストとすれば各操作O(log²(P+1))、構築O(P log²(P+1))以下・領域O(P log(P+1))。大きい係数型では演算費用も数えます。

未知の更新隅は使えません。queryの端点は事前登録不要ですが、順序付きで必要な整数演算が表現可能であることが前提です。get(x,y)は単位矩形を使うため、x+1/y+1の表現も必要です。空矩形更新は何もしません。全域が小さい固定格子にはdense、登録なしの大きい固定格子にはsparse版もあります。

## 最小例

> **Nim版・構成による制約** v0.5.3 の検証で Nim 1.6.20 は失敗しました。 Nim 2.2.4／2.2.10（C++／ORC、チェック有効）では実行できました。

```nim
import atcoder/extra/structure/compressed_range_fenwicktree_2d
import atcoder/extra/monoid/monoid
proc plus(a, b: int64): int64 = a + b
proc zero(): int64 = 0
proc negate(a: int64): int64 = -a
type Sum = CommutativeGroupOf(int64, plus, zero, negate)
let corners = @[(x: 0, y: 1), (x: 0, y: 4), (x: 3, y: 1), (x: 3, y: 4)]
var tree = initCompressedRangeFenwickTree2D(corners, Sum)
tree.add(0, 3, 1, 4, 5'i64)
doAssert tree.sum(0, 3, 1, 4) == 45
doAssert tree.get(2, 2) == 5
```

## 使い分け・検証

[区間クエリの選択ガイド](../../guide/range_queries.html)と`tests/extra/structure/compressed_range_fenwicktree_2d_contract.nim`を参照してください。既存の正当性結果はsource同一性を確認して再利用し、Library Checkerでの新しいACとは扱いません。

このfactory例のNim1.6は既知のMonoid overload/typedesc非対応のためSKIPし、過去のFAILを保持します。本体・Nim1.6用候補はここでは変更していません。
