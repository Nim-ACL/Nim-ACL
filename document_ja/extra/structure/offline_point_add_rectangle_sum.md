# オフラインの点追加・矩形和

点の重みの追加と矩形内の重みの和を、操作列を登録してからまとめて処理します。各問い合わせには、それより後に登録した追加を含めません。

## 最小例

```nim
import atcoder/extra/structure/offline_point_add_rectangle_sum
type Ops = object
proc zero(_:typedesc[Ops]):int64 = 0
proc add(_:typedesc[Ops],a,b:int64):int64 = a+b
proc sub(_:typedesc[Ops],a,b:int64):int64 = a-b
let initial = @[(x:1,y:2,weight:7'i64)]
var solver=initOfflinePointAddRectangleSum[int64,Ops](initial,Ops)
let before=solver.addRectangleQuery(0,3,0,4)
solver.addPoint(2,2,5'i64)
let after=solver.addRectangleQuery(0,3,0,4)
let empty=solver.addRectangleQuery(1,1,0,4)
let answers=solver.solve()
doAssert answers[before]==7 and answers[after]==12
doAssert answers[empty]==0 and solver.queryCount()==3
doAssert solver.solve()==answers
```

## 推奨API

| 操作 | API |
| --- | --- |
| 初期点を登録 | `initOfflinePointAddRectangleSum[S,Ops](points, Ops)` |
| 点の重みを追加 | `solver.addPoint(x, y, weight)` |
| 矩形和を登録・回答IDを取得 | `solver.addRectangleQuery(xBegin, xEnd, yBegin, yEnd)` |
| 問い合わせ数 | `solver.queryCount()` |
| 回答列を計算 | `solver.solve()` |

初期点は `(x:int,y:int,weight:S)` の列です。同じ座標への複数の追加は累積します。矩形は `[xBegin,xEnd) × [yBegin,yEnd)` で、空矩形の答えは単位元です。端点を逆転させないでください。座標は整数で、点と一致しない問い合わせ境界も使えます。

## 代数と所有権

`zero(Ops)`, `add(Ops,a,b)`, `sub(Ops,a,b)` を呼出し側に定義し、可換群の零・和・差を表す必要があります。戻り値や中間値が `S` に収まる入力を使います。min/maxだけのモノイドでは矩形の包除に必要な差を作れません。

`solve()` は登録順の各問い合わせに対応する新しい回答列を返し、登録済みの操作列は変更しません。再実行も、さらに操作を登録してからの再実行もできますが、毎回最初から計算します。深いコピーを一般的に保証するAPIではなく、`ref` 等を含む `S` のコピーはその型の通常の規則に従います。

## 計算量

初期点数と全登録操作数の合計をNとすると、`solve()` は $O(N\log^2(N+2))$ 時間、$O(N\log(N+2))$ 領域です。更新点のy座標を複数のFenwick節へ登録し、それぞれをsortする実装です。旧説明の一律 $O(N)$ 補助領域とは異なります。操作登録は償却 $O(1)$、問い合わせ数の取得は $O(1)$ です。群演算・値コピーを定数時間とした上界で、大きい値型ではその費用も加わります。

## 使い分け・練習

更新がなければ [StaticRectangleSum](static_rectangle_sum.html) が構築後の問い合わせを高速に処理します。更新座標を先に登録し、途中で回答が必要なら [CompressedFenwickTree2D](compressed_fenwicktree_2d.html) を選びます。矩形全体への加算は [OfflineRectangleAddPointGet](offline_rectangle_add_point_get.html) または [OfflineRectangleAddRectangleSum](offline_rectangle_add_rectangle_sum.html) と区別してください。

[Library CheckerのPoint Add Rectangle Sum](https://judge.yosupo.jp/problem/point_add_rectangle_sum) が関連問題です。対応テストは `tests/extra/structure/offline_point_add_rectangle_sum_contract.nim`。局所例の成功とオンライン判定のACは区別します。
