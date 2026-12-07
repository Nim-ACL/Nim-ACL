# 疎2D Segment Tree

広い固定格子に必要な部分だけ木を作り、一点置換と矩形集約を行います。

## 最小実行例

> **Nim版・構成による制約** v0.5.3 の検証で Nim 1.6.20 は失敗しました。 Nim 2.2.4／2.2.10（C++／ORC、チェック有効）では実行できました。

```nim
import atcoder/extra/structure/sparse_segtree_2d
import atcoder/extra/monoid/monoid
proc plus(a, b: int): int = a + b
proc zero(): int = 0
type Sum = CommutativeMonoidOf(int, plus, zero)
var tree = initSparseSegTree2D(1_000_000, 1_000_000, Sum)
tree[4, 900] = 7
tree[8, 900] = 2
doAssert tree.prod(0, 10, 800, 1000) == 9
doAssert tree[4, 901] == 0
doAssert tree.allProd() == 9
```

## 推奨API

`initSparseSegTree2D(height,width,CM)`で固定した非負サイズを指定します。`set(row,col,x)`、`get(row,col)`、`tree[row,col]`、`tree[row,col]=x`、`prod(rowBegin,rowEnd,colBegin,colEnd)`、`allProd()`、`height`、`width`を使います。点の座標を事前登録する必要はなく、未更新点は単位元です。

## 2D API規約・前提条件

順序はサイズが(height,width)、添字が(row,col)、矩形が`[rowBegin,rowEnd) × [colBegin,colEnd)`です。CMは可換モノイドを指定します。可換性をコンパイラが証明するわけではありません。

負のサイズはValueError、格子外の点や逆転・範囲外の矩形はIndexDefectとなる明示チェックがあります。いずれかのサイズが0でも構築・空矩形取得は可能ですが、有効な点はありません。空矩形は単位元です。格子のサイズを構築後に変更するAPIはありません。値の加算等が整数型の範囲に収まるかは別途確認します。

## 記憶領域・現在のコピー費用

構築はO(1)で、読取りによるnode追加はありません。更新では行木の経路ごとに列木を持ち、構造上の訪問数と新node数はO(log(H+1) log(W+1))です。K回の更新によるnode数の上限はO(K log(H+1) log(W+1))で、実際には同じ経路を共有します。

**現在の実装を無条件に対数時間とは扱えません。** 内部readPayloadが列arenaを値として返し、そのseq全体のコピーを生む経路があります。Nim 2.2.4/2.2.10のC++ refc checkedで、コピーを計数するpayloadを使うと、1・8・64点に対するallProd/getがそれぞれ12・23・132回のpayloadコピーを行いました。生成C++にもその配列コピーを確認しています。これは正式な時間・RSS測定ではありません。

訪問した行nodeの列arenaをコピーする費用を、構造の探索費用へ加算する必要があります。特にallProdは現在rootの列arenaをコピーする経路を通るためO(1)とは保証しません。大きなオンライン入力ではこの費用を確認し、事前登録できるなら座標圧縮型も比較してください。コピー削減は既存API・所有権・例外時の挙動を維持して別候補で検証する課題です。

## 使い分け・検証

密な格子には[DenseSegTree2D](dense_segtree_2d.html)、更新位置が既知なら[CompressedSegTree2D](compressed_segtree_2d.html)が候補です。[区間クエリガイド](../../guide/range_queries.html)で用途を比較できます。代入を永続snapshotの作成APIとは扱わず、payload内部のrefの共有は通常のNimの意味に従います。

関連契約は`tests/extra/structure/sparse_segtree_2d_contract.nim`、sourceは`src/atcoder/extra/structure/sparse_segtree_2d.nim`です。`-d:naclSparseSegTree2DContract`時の`debugOuterNodeCount`・`debugTotalInnerNodeCount`は検証用で、通常の利用APIではありません。

Nim 1.6.20では既存Monoid依存のimportにoverload曖昧性があります。上の使用例のNim 2.2.4/2.2.10での実行確認と区別します。
