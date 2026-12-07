# 静的な重み付き点集合の矩形和

重み付きの点を一度構築し、指定した矩形に含まれる重みの和を求めます。座標を持つ点集合向けで、密な二次元配列を確保する必要はありません。

## 最小例

```nim
import atcoder/extra/structure/static_rectangle_sum
type Ops = object
proc zero(_:typedesc[Ops]):int64 = 0
proc add(_:typedesc[Ops],a,b:int64):int64 = a+b
proc sub(_:typedesc[Ops],a,b:int64):int64 = a-b
let points = @[(x:1,y:2,weight:7'i64),(x:1,y:2,weight:3'i64),
               (x:3,y:4,weight: -2'i64)]
let table=initStaticRectangleSum[int64,Ops](points,Ops)
doAssert table.pointCount()==3 and table.allSum()==8
doAssert table.sum(0,3,0,4)==10
doAssert table.sum(0,4,0,5)==8
doAssert table.sum(1,1,0,5)==0
```

## 推奨APIと契約

`initStaticRectangleSum[S,Ops](points,Ops)` に `(x:int,y:int,weight:S)` の列を渡します。`pointCount()` は重複を含む登録点数、`allSum()` は全点の重みの和です。`sum(xBegin,xEnd,yBegin,yEnd)` は `[xBegin,xEnd) × [yBegin,yEnd)` 内の和を返します。同座標の点もそれぞれ加算し、負の重みも群演算が正しく扱う範囲で利用できます。

`zero(Ops)`, `add(Ops,a,b)`, `sub(Ops,a,b)` で可換群を定義します。空の点集合を構築でき、空矩形・点を含まない矩形の答えは零です。端点は同順に並べ、演算値や内部添字は型に収めます。上端は含まないため、`int.high` の点まで含めるために `int.high+1` を計算してはいけません。全体の和は `allSum()` で取得できます。

## 計算量と保存形式

点数Nに対し、構築は $O(N\log(N+2))$ 時間・領域、矩形和は $O(\log(N+2))$ 時間、`pointCount()` / `allSum()` は $O(1)$ です。x座標順のprefixごとに永続segment treeのrootを作り、二つのprefixの差から答えます。群演算と値コピーが定数時間である場合の上界です。構築後の点追加・重み変更のAPIはありません。入力列のsortはコピー上で行います。`S` に参照を含む場合は通常のコピー規則に従います。

## 使い分け・練習

更新がある場合は [OfflinePointAddRectangleSum](offline_point_add_rectangle_sum.html) または [CompressedFenwickTree2D](compressed_fenwicktree_2d.html) を選びます。重み和ではなく、点の個数やx範囲内のyの順序統計が必要なら [StaticWaveletMatrix2D](static_wavelet_matrix_2d.html) を使います。密な格子の静的な和は二次元累積和が簡潔です。

[Library Checker Rectangle Sum](https://judge.yosupo.jp/problem/rectangle_sum) が関連問題です。契約回帰は `tests/extra/structure/static_rectangle_sum_contract.nim`。このページの最小例は3バージョンのC++/refc/checkedを対象に確認します。
