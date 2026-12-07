# 密な二次元Dual Segment Tree

長方形の格子に矩形作用を追加し、指定した1マスの現在値を取得します。矩形全体の和・min等を返す構造ではありません。

## 最小例

> **Nim版・構成による制約** v0.5.3 の検証で Nim 1.6.20 は失敗しました。 Nim 2.2.4／2.2.10（C++／ORC、チェック有効）では実行できました。

```nim
import atcoder/extra/structure/dense_dual_segtree_2d
import atcoder/extra/monoid/monoid
proc plus(a,b:int64):int64 = a+b
proc zero():int64 = 0
type Sum = CommutativeMonoidOf(int64,plus,zero)
type Mapper = object
proc mapping(_:typedesc[Mapper],action,value:int64):int64 = value+action
var tree = initDenseDualSegTree2D(3,4,0'i64,Sum,Mapper)
tree.apply(0,2,1,4,7'i64)
tree.apply(1,3,0,2, -2'i64)
doAssert tree[1,1]==5 and tree[2,3]==0
```

## 推奨API

`initDenseDualSegTree2D(height,width,initialValue,FM,Mapper)` または `(values,FM,Mapper)` で構築します。`apply(rowBegin,rowEnd,colBegin,colEnd,action)` が半開矩形へ作用し、`get(row,col)` / `tree[row,col]` が一点を返します。`height()` / `width()` は寸法です。後から初期値をsetするAPIや矩形集約APIはありません。

FMは可換な作用の合成モノイドです。`mapping(Mapper,action,value)` は `mapping(e,x)=x` と合成の法則を満たします。値Sそのものに集約用のモノイドは要求しません。可換性は二次元の複数の経路でtagを合わせるために必要です。非可換な更新の時系列を保存する構造として使わないでください。

## 範囲・費用・コピー

寸法は非負、点は格子内、矩形の端点はそれぞれ `0<=begin<=end<=dimension` です。空更新は何もしません。二重seqの行長は等しくしてください。正のH,Wでは構築・記憶量 $O(HW)$、矩形更新と一点取得 $O(\log(H+1)\log(W+1))$ です。ゼロ寸法でもtag用の最小サイズを確保するため、一般の記憶量の上界は $O((H+1)(W+1))$ とします。演算・mapping・コピーが定数時間の場合です。

初期値を全マスへ入れる操作や配列からの構築は、通常の値コピーです。`ref` payloadの独立cloneではありません。内部の2の冪・倍の配列長・演算値がintとメモリに収まる必要があります。

## 使い分け

点が少なく事前に登録できるなら [CompressedDualSegTree2D](compressed_dual_segtree_2d.html)、巨大な固定格子をオンラインで扱うなら [SparseDualSegTree2D](sparse_dual_segtree_2d.html) を比較します。矩形和が必要なら、Lazy/Fenwick系の対応する作用契約を選んでください。回帰: `tests/extra/structure/dense_dual_segtree_2d_contract.nim`。

## バージョンと検証範囲

この例はNim 2.2.4/2.2.10のC++/refc/checkedで確認します。Nim 1.6.20は既存Monoidのimport/overload曖昧性があるため、この変更で再対応したとは扱いません。既知の同一sourceの失敗を繰り返さず、今回の例の1.6実行はSKIPとします。ライブラリ本体は変更していません。
