# 二次元Sparse Table

静的な長方形の配列に対し、矩形の最小値・最大値等を求めます。重なる領域をまとめるので、同じ値を2回集約しても変わらない演算を使います。

## 最小例

> **Nim版・構成による制約** v0.5.3 の検証で Nim 1.6.20 は失敗しました。 Nim 2.2.4／2.2.10（C++／ORC、チェック有効）では実行できました。

```nim
import atcoder/extra/structure/dense_sparse_table_2d
import atcoder/extra/monoid/monoid
proc smaller(a,b:int):int = min(a,b)
proc infinity():int = int.high
type Min = CommutativeMonoidOf(int,smaller,infinity)
let values = @[@[3,1,7],@[4,2,9]]
let table = initDenseSparseTable2D[Min](values,Min)
doAssert table.prod(0,2,0,3)==1 and table[1,2]==9
```

## APIと代数条件

`initDenseSparseTable2D[CM](values, CM)` は `seq[seq[CM.value_type]]` から構築します。`initDenseSparseTable2D(height,width,CM)` は全要素を `CM.e()` にします。`height()` / `width()` は寸法、`get(row,col)` / `table[row,col]` は一点、`prod(rowBegin,rowEnd,colBegin,colEnd)` は半開矩形、`allProd()` は全体の集約です。

結合則・単位元・可換性に加え、冪等性 `CM.op(x,x)==x` が必要です。コンパイラのCommutativeMonoid判定は冪等性の証明ではありません。min/max/gcd/bitwise AND/OR等を、適切な単位元で使います。和・xor・積などを一般にこの重複方式で集約することはできません。

## 範囲・計算量・所有権

`0<=rowBegin<=rowEnd<=H`, `0<=colBegin<=colEnd<=W` とします。空矩形は単位元、空の寸法も構築できますが、有効な一点はありません。二重seqは各行の長さが等しい必要があり、0行で正の幅を表す場合は寸法コンストラクタを使います。

正のH,Wでは構築・記憶量は $O(HW\log(H+1)\log(W+1))$、さらにlog表に $O(H+W)$ を使います。矩形問い合わせは4ブロック・最大3回の結合で $O(1)$、一点と寸法も $O(1)$ です。演算・値コピーを定数時間とした上界です。構築後の更新はできず、`ref` を含む値の深いsnapshotを保証しません。添字・2の冪のサイズ・確保量が型とメモリに収まる入力を使います。

## 使い分け

冪等性がなければ [DenseDisjointSparseTable2D](dense_disjoint_sparse_table_2d.html)、更新があれば [DenseSegTree2D](dense_segtree_2d.html) を選びます。和だけの静的な密行列には二次元累積和の方が小さい記憶量で済みます。回帰: `tests/extra/structure/dense_sparse_table_2d_contract.nim`。

## バージョンと検証範囲

この例はNim 2.2.4/2.2.10のC++/refc/checkedで確認します。Nim 1.6.20は既存Monoidのimport/overload曖昧性があるため、この変更で再対応したとは扱いません。既知の同一sourceの失敗を繰り返さず、今回の例の1.6実行はSKIPとします。ライブラリ本体は変更していません。

行列要素の型がCMに依存するため、この例では既存の明示的な `[CM]` 指定を使います。単なる `(...,CM)` からの推論を前提にしません。
