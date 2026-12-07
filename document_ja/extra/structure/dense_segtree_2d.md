# 密2D Segment Tree

密な格子の一点置換と矩形集約を行います。

## 最小実行例

> **Nim版・構成による制約** v0.5.3 の検証で Nim 1.6.20 は失敗しました。 Nim 2.2.4／2.2.10（C++／ORC、チェック有効）では実行できました。

```nim
import atcoder/extra/structure/dense_segtree_2d
import atcoder/extra/monoid/monoid
proc plus(a, b: int64): int64 = a + b
proc zero(): int64 = 0
type Sum = CommutativeMonoidOf(int64, plus, zero)
var tree = initDenseSegTree2D(2, 3, Sum)
tree.set(1, 2, 7'i64)
doAssert tree.prod(0, 2, 1, 3) == 7
doAssert tree.get(0, 0) == 0
doAssert tree.allProd() == 7
```

## 推奨API

`initDenseSegTree2D(height,width,CM)`、長方形の`seq[seq[S]]`からのconstructor、`set(row,col,x)`、`get(row,col)`、`prod(rowBegin,rowEnd,colBegin,colEnd)`、`allProd()`を使います。`tree[row,col]`は取得用で、一点置換にはsetを使います。

## 前提条件・計算量

CMは可換モノイドです。可換性はコンパイラが証明するものではなく、二次元の分解順に依存しないための契約です。高さ・幅は非負、点は格子内、矩形は`[rowBegin,rowEnd) × [colBegin,colEnd)`で各端点は0以上かつ高さ・幅以下、始点は終点以下にします。空矩形は単位元です。密な入力配列は長方形にします。

格子の各方向を2の冪へ切り上げます。構築・記憶領域はO(max(1,H) max(1,W))で、片方が0でも他方の方向のpaddingは確保します。set/prodはO(log(H+1) log(W+1))、get/allProdはO(1)。モノイド演算・値コピーをO(1)とした計算量です。サイズ計算・確保・値の演算が使用する整数型と利用可能メモリに収まる必要があります。

## 使い分け・検証

密な表を使えるなら本構造、更新座標が既知で疎なら[CompressedSegTree2D](compressed_segtree_2d.html)、座標の事前登録ができないなら[SparseSegTree2D](sparse_segtree_2d.html)を比較します。[区間クエリガイド](../../guide/range_queries.html)も参照してください。

契約回帰は`tests/extra/structure/dense_segtree_2d_contract.nim`です。[Library Checker](https://judge.yosupo.jp/)の矩形和問題は練習例で、個別moduleのOJ認証は検証記録と区別してください。

Nim 1.6.20では依存する既存Monoid moduleのimportにoverload曖昧性があります。Nim 2.2.4/2.2.10の使用例検証とは区別します。
