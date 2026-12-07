# オフラインの矩形加算・セル和

整数格子の単位セルに矩形加算を行い、別の矩形内のセル値の和を求めます。登録済みの点集合だけの和ではなく、矩形内の各整数座標セルが対象です。

## 動作する有限加法群の例

下例は10^9+7を法とする加法群です。重みと群演算の結果は常に `0..<Modulus` に保ちます。`negative` は加法的逆元で、逆数ではありません。

> **Nim版・構成による制約** v0.5.3 の検証で Nim 1.6.20 は失敗しました。 Nim 2.2.4／2.2.10（C++／ORC、チェック有効）では実行できました。

```nim
import atcoder/extra/structure/offline_rectangle_add_rectangle_sum
import atcoder/extra/monoid/monoid
const Modulus=1_000_000_007'u64
proc plus(a,b:uint64):uint64 =
  let value=a+b
  if value>=Modulus:value-Modulus else:value
proc zero():uint64 = 0'u64
proc negative(a:uint64):uint64 = (if a==0:0'u64 else:Modulus-a)
type Add=CommutativeGroupOf(uint64,plus,zero,negative)
let initial = @[(xLeft:0,xRight:2,yLower:1,yUpper:4,weight:7'u64)]
var solver=initOfflineRectangleAddRectangleSum[Add](initial,Add)
let before=solver.addRectangleQuery(0,3,0,5)
solver.addRectangle(1,3,2,5,5'u64)
let after=solver.addRectangleQuery(0,3,0,5)
let empty=solver.addRectangleQuery(0,0,0,5)
let answer=solver.solve()
doAssert answer[before]==42'u64 and answer[after]==72'u64 and answer[empty]==0'u64
doAssert solver.queryCount()==3 and solver.solve()==answer
```

## 推奨API

`initOfflineRectangleAddRectangleSum[CG](initialRectangles,CG)`、`addRectangle(xLeft,xRight,yLower,yUpper,weight)`、`addRectangleQuery(xLeft,xRight,yLower,yUpper)`、`queryCount()`、`solve()` を使います。問い合わせは登録IDを返します。上例の最初の矩形は6セルなので、重み7の和は42です。空の問い合わせは単位元です。

## 共通契約・所有権

矩形は `[xLeft,xRight) × [yLower,yUpper)`、端点は各軸で昇順です。初期矩形は全イベントより先に有効になり、その後の追加と問い合わせは登録順で処理します。空更新は効果がありません。`solve()` は問い合わせID順の新しい回答列を返し、操作列を消費しないため再実行できます。操作をさらに登録した場合も、毎回最初から再計算します。

CGは可換群で、`op`、`e`、`inv` が結合・単位元・加法的な逆元を表します。Modintの乗法的逆数と、この例の加法的逆元を混同しないでください。参照を含む値のコピーは通常のNimの規則で、独立したdeep cloneではありません。

Nim 1.6.20は既存Monoid moduleの曖昧性があるため、この例の新しい実行はSKIPです。Nim 2.2.4/2.2.10・C++/refc/checkedの実行例と区別します。本体は変更していません。

## 整数とコンパイラの制限

内部では符号付き座標を順序を保つuintのrankへ写し、係数を繰り返し加算します。0付近でもrankは約2^(bit幅−1)です。**最終結果がint64に収まるだけでは不十分です。** 小さい座標と重み7、最終結果42の例でも、int64の加法群では係数計算中にOverflowDefectとなるchecked実行を保存しています。必要な全中間値を表現できる群を使ってください。チェックを無効化して符号付きoverflowに依存する方法は勧めません。

また `CommutativeGroupOf(modint998244353,...)` をこのnested係数型と組み合わせた最小例は、Nim 2.2.4/2.2.10のコンパイルでSIGSEGVとなりました。Modint全体の非対応とは一般化せず、その例を成功例へ数えていません。上の既存回帰と同じprimitive uint64群では実行できています。コンパイラ本体は変更していません。

## 計算量と使い分け

Nを初期矩形と全イベントの合計、Bをuintのbit幅とします。係数の自然数倍は最大Bステップで、全体の上界は $O(N\log^2(N+2)+NB)$ 群演算、領域 $O(N\log(N+2))$。固定幅ではBは固定です。値の演算・コピー費用は別に加えます。4隅の係数を [OfflinePointAddRectangleSum](offline_point_add_rectangle_sum.html) へ渡す実装で、新しいringやfieldを要求するAPIではありません。

一点取得だけなら [OfflineRectangleAddPointGet](offline_rectangle_add_point_get.html)、重み付き点の静的な和なら [StaticRectangleSum](static_rectangle_sum.html) を選びます。契約回帰は `tests/extra/structure/offline_rectangle_add_rectangle_sum_contract.nim`。その大きなoracleの結果と、このページの小例の確認は別のscopeです。
