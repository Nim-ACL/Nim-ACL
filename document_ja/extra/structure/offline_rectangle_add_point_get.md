# オフラインの矩形加算・一点取得

矩形の重みの追加と任意の整数座標の値の問い合わせを、操作列として登録してからまとめて処理します。格子全体を確保せず、更新の角の座標を内部で圧縮します。

## 最小例

> **Nim版・構成による制約** v0.5.3 の検証で Nim 1.6.20 は失敗しました。 Nim 2.2.4／2.2.10（C++／ORC、チェック有効）では実行できました。

```nim
import atcoder/extra/structure/offline_rectangle_add_point_get
import atcoder/extra/monoid/monoid
proc plus(a,b:int64):int64 = a+b
proc zero():int64 = 0
proc negative(a:int64):int64 = -a
type Add = CommutativeGroupOf(int64,plus,zero,negative)
let initial = @[(xLeft:0,xRight:2,yLower:1,yUpper:4,weight:7'i64)]
var solver=initOfflineRectangleAddPointGet[Add](initial,Add)
let before=solver.addPointQuery(1,2)
solver.addRectangle(1,3,2,5,5'i64)
let after=solver.addPointQuery(1,2)
let outside=solver.addPointQuery(-1,0)
let answer=solver.solve()
doAssert answer[before]==7 and answer[after]==12 and answer[outside]==0
doAssert solver.queryCount()==3 and solver.solve()==answer
```

## 推奨API

`initOfflineRectangleAddPointGet[CG](initialRectangles,CG)` に `(xLeft,xRight,yLower,yUpper,weight)` のseqを渡します。`addRectangle(xLeft,xRight,yLower,yUpper,weight)` が更新、`addPointQuery(x,y)` が問い合わせを登録してIDを返します。`queryCount()` は問い合わせ数、`solve()` は回答列です。

点の問い合わせ座標を先に登録する必要はありません。同じ矩形の更新も重ねて加算されます。半開矩形の左下端は含み、右上端は含みません。覆われていない点は単位元を返します。矩形内の点の個数や和を求める機能とは異なります。

## 共通契約・所有権

矩形は `[xLeft,xRight) × [yLower,yUpper)`、端点は各軸で昇順です。初期矩形は全イベントより先に有効になり、その後の追加と問い合わせは登録順で処理します。空更新は効果がありません。`solve()` は問い合わせID順の新しい回答列を返し、操作列を消費しないため再実行できます。操作をさらに登録した場合も、毎回最初から再計算します。

CGは可換群で、`op`、`e`、`inv` が結合・単位元・加法的な逆元を表します。Modintの乗法的逆数と、この例の加法的逆元を混同しないでください。参照を含む値のコピーは通常のNimの規則で、独立したdeep cloneではありません。

Nim 1.6.20は既存Monoid moduleの曖昧性があるため、この例の新しい実行はSKIPです。Nim 2.2.4/2.2.10・C++/refc/checkedの実行例と区別します。本体は変更していません。

## 計算量・使い分け

初期矩形数と全イベント数の合計をNとして、solveは $O(N\log^2(N+2))$ 時間、$O(N\log(N+2))$ 領域です。角をCompressedDualFenwickTree2Dへ登録し、各x節のy座標をsortします。登録は償却 $O(1)$、queryCountは $O(1)$。群演算・コピーを定数時間とした上界で、すべての中間値が型に収まる必要があります。

途中で即時回答が必要なら [CompressedDualFenwickTree2D](compressed_dual_fenwicktree_2d.html)、矩形全体のセル和なら [OfflineRectangleAddRectangleSum](offline_rectangle_add_rectangle_sum.html) を使います。点を追加して矩形和を求める [OfflinePointAddRectangleSum](offline_point_add_rectangle_sum.html) とは操作の向きが逆です。回帰: `tests/extra/structure/offline_rectangle_add_point_get_contract.nim`。
