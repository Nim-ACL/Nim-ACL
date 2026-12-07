# 二次元Disjoint Sparse Table

静的な長方形配列の矩形を、重ならないブロックに分けて集約します。和のように冪等でない演算も扱えます。

## 最小例

> **Nim版・構成による制約** v0.5.3 の検証で Nim 1.6.20 は失敗しました。 Nim 2.2.4／2.2.10（C++／ORC、チェック有効）では実行できました。

```nim
import atcoder/extra/structure/dense_disjoint_sparse_table_2d
import atcoder/extra/monoid/monoid
proc plus(a,b:int64):int64 = a+b
proc zero():int64 = 0
type Sum = CommutativeMonoidOf(int64,plus,zero)
let values = @[@[3'i64,1,7],@[4'i64,2,9]]
let table = initDenseDisjointSparseTable2D[Sum](values,Sum)
doAssert table.prod(0,2,0,3)==26 and table[1,2]==9
```

## 推奨APIと契約

`initDenseDisjointSparseTable2D[CM](values,CM)` または `(height,width,CM)` で構築します。寸法指定は単位元で初期化します。`prod(rowBegin,rowEnd,colBegin,colEnd)`, `allProd()`, `get(row,col)` / `table[row,col]`, `height()` / `width()` を提供します。可換モノイドを使い、冪等性は不要です。二次元の分割順によらないための可換性が必要で、非可換な一次元DSTと同じ契約にはしません。

範囲は `[rowBegin,rowEnd) × [colBegin,colEnd)` で、端点を寸法内の昇順にします。空矩形は単位元、二重seqは長方形です。0行で正の幅を持つ場合は寸法コンストラクタを使います。更新APIはなく、値のコピーは通常のNimの規則に従います。

## 実装の費用

正のH,Wに対し、構築・記憶量は $O(HW\log(H+1)\log(W+1))$ です。矩形の結合演算は最大3回です。ただし、**現行の最高bit探索はshiftのループ**であり、level選択には $O(\log(H+1)+\log(W+1))$ 回のステップを使います。固定幅intでは型のbit数で制限されますが、全問い合わせが無条件に定数ステップの実装だとは説明しません。一点・寸法取得は $O(1)$ です。全内部サイズと演算を型・メモリに収めてください。

## 使い分け

min/max等なら [DenseSparseTable2D](dense_sparse_table_2d.html) も比較します。静的な和だけなら二次元累積和、更新が必要なら [DenseSegTree2D](dense_segtree_2d.html) を使います。一般の静的な可換モノイドがこの構造の対象です。回帰: `tests/extra/structure/dense_disjoint_sparse_table_2d_contract.nim`。

## バージョンと検証範囲

この例はNim 2.2.4/2.2.10のC++/refc/checkedで確認します。Nim 1.6.20は既存Monoidのimport/overload曖昧性があるため、この変更で再対応したとは扱いません。既知の同一sourceの失敗を繰り返さず、今回の例の1.6実行はSKIPとします。ライブラリ本体は変更していません。

行列要素の型がCMに依存するため、この例では既存の明示的な `[CM]` 指定を使います。単なる `(...,CM)` からの推論を前提にしません。
