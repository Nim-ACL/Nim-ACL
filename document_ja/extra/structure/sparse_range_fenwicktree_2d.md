# SparseRangeFenwickTree2D

固定格子の矩形加算・矩形和・一点取得です。構築は(height,width)、矩形は(rowBegin,rowEnd,colBegin,colEnd)で、[rowBegin,rowEnd)×[colBegin,colEnd)を表します。空矩形の更新は何もせず、空矩形の和はT(0)。逆転した範囲は契約外です。

Tには零、加減算、座標による整数倍が必要です。中間の係数演算・添字を表現可能にしてください。4本のFenwickを使い、矩形更新/照会はO(log(H+1)log(W+1))の係数演算です。

疎な版は4つのhash tableを使い、初期化O(1)、操作は期待対数時間です。読み取りは節点を増やしません。K回の更新で内部節点数はO(min(HW,K log(H+1)log(W+1)))です。

dense/sparseは内部の四隅係数・prefix式・検査だけを共通templateから展開します。格納法、構築、節点移動、公開型は独立です。追加の実行時ラッパーや作業bufferへ置き換えていません。

## 最小例

```nim
import atcoder/extra/structure/sparse_range_fenwicktree_2d
var tree = initSparseRangeFenwickTree2D[int64](2, 3)
tree.add(0, 2, 1, 3, 4'i64)
doAssert tree.sum(0, 2, 0, 3) == 16
doAssert tree.get(1, 2) == 4
```

## 使い分け・検証

[区間クエリの選択ガイド](../../guide/range_queries.html)と`tests/extra/structure/sparse_range_fenwicktree_2d_contract.nim`を参照してください。既存の正当性結果はsource同一性を確認して再利用し、Library Checkerでの新しいACとは扱いません。


## 格納方式の詳細

## 既存の詳細リファレンス

`atcoder/extra/structure/sparse_range_fenwicktree_2d` の公開 API リファレンスです。
このページの API 一覧は、現在の source の export 宣言から構成しています。

## インポート

```nim
import atcoder/extra/structure/sparse_range_fenwicktree_2d
```

## 2D API 規約

二次元サイズは `(height, width)`、添字・範囲は `(row, col)` の順で扱います。

## dense 版との共通処理と格納方式

両版とも `initDenseRangeFenwickTree2D[T]` / `initSparseRangeFenwickTree2D[T]`
で構築し、`add(rowBegin, rowEnd, colBegin, colEnd, delta)`、
`sum(rowBegin, rowEnd, colBegin, colEnd)`、`get(row, col)` を使います。
矩形は半開区間です。空範囲への加算は何もせず、空範囲の和は `T(0)` です。
公開型は別々で、相互変換や型の別名化は行いません。

| 特性 | dense 版 | sparse 版 |
|---|---|---|
| 内部格納 | 二次元配列 4 本 | ハッシュテーブル 4 個 |
| 初期化 | O((H+1)(W+1)) | O(1) |
| 矩形加算・矩形和・一点取得 | O(log(H+1) log(W+1)) | 期待 O(log(H+1) log(W+1)) |
| メモリ | 4(H+1)(W+1) 個の T と行管理領域 | 更新で触れた内部節点分。ハッシュ管理領域を含む |

表の対数計算量は H, W > 0 の場合です。空範囲の操作は O(1) です。

sparse 版の節点数は、矩形更新回数を k とすると
O(min(HW, k log(H+1) log(W+1))) です。読み取りでは節点を追加しません。
格子全体を使う場合は dense 版がハッシュの費用を避けられます。
巨大な座標領域で更新箇所が少ない場合は sparse 版が適しています。
sparse 版は `high(int)` に近い添字での安全な節点移動も維持しています。

`internal/range_fenwicktree_2d_core.nim` のテンプレートで、四隅の係数、
prefix 和の数式、範囲検査だけを共通化しています。構築処理、格納方式、
Fenwick 木の節点移動は各バックエンドに残しています。
テンプレートは既存 proc の本体へ展開され、追加の作業バッファや実行時の呼び出し層は作りません。
数値型 T の演算順序と変換順序も従来どおりです。共通化による速度向上は目的としていません。

## 公開 API

| 種別 | シンボル | source line |
|---|---|---:|
| `type` | `SparseRangeFenwickTree2D` | 8 |
| `proc` | `initSparseRangeFenwickTree2D` | 16 |
| `proc` | `add` | 65 |
| `proc` | `sum` | 75 |
| `proc` | `get` | 84 |

## 検証

関連する tracked test / contract:

- `tests/extra/structure/sparse_range_fenwicktree_2d_contract.nim`
- `tests/test_range_fenwick_2d_shared.nim`
- `tests/test_extra_range_fenwick_2d_coexistence.nim`

## ソース

- `src/atcoder/extra/structure/sparse_range_fenwicktree_2d.nim`
