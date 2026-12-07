# 登録点への矩形作用・一点取得

先に登録した疎な整数座標の点だけを対象に、矩形作用と一点取得を行います。座標全体の密な格子は確保しません。

## 最小例

> **Nim版・構成による制約** v0.5.3 の検証で Nim 1.6.20 は失敗しました。 Nim 2.2.4／2.2.10（C++／ORC、チェック有効）では実行できました。

```nim
import atcoder/extra/structure/compressed_dual_segtree_2d
import atcoder/extra/monoid/monoid
proc plus(a,b:int64):int64 = a+b
proc zero():int64 = 0
type Sum = CommutativeMonoidOf(int64,plus,zero)
type Mapper = object
proc mapping(_:typedesc[Mapper],action,value:int64):int64 = value+action
var builder = initCompressedDualSegTree2DBuilder(int64,Sum,Mapper)
builder.addPoint(-5,2,10'i64)
builder.addPoint(100,9,20'i64)
var tree = builder.build()
tree.apply(-10,0,0,3,7'i64)
doAssert tree[-5,2]==17 and tree[100,9]==20
doAssert tree.pointCount()==2 and not tree.containsPoint(0,0)
```

## 構築とAPI

`initCompressedDualSegTree2DBuilder(S,FM,Mapper)`、`builder.addPoint(x,y,initialValue)`、`builder.build()` の順で構築します。同じ座標を重複登録するとbuildがValueErrorです。builderは消費せず、点集合を変えて別のtreeをbuildできますが、既存treeに新しい点を追加するAPIではありません。

`tree.apply(xLeft,xRight,yLower,yUpper,action)` は左閉右開の矩形内の登録点だけに作用します。更新境界を登録点の座標に合わせる必要はありません。`get(x,y)` / `tree[x,y]` は登録点の値を返し、未登録点ではValueErrorです。`containsPoint(x,y)` で登録を確認でき、`pointCount()` は登録点数です。空の点集合も構築できます。点集合や初期値を後からsetする機能、矩形集約はありません。

FMは可換モノイドの作用合成、`mapping(Mapper,f,x)` は単位元と合成に整合する作用です。非可換更新を順番通りに実行する一般のLazy Segment Treeとは異なります。Sの深いコピーやrefの独立保存は保証しません。

## 費用と制約

N登録点に対し、各x節のy列を別々にsortする構築は $O(N\log^2(N+2))$、保存量は $O(N\log(N+2))$。更新・取得は $O(\log^2(N+2))$、点数は $O(1)$、登録判定は通常のhash tableの想定で平均 $O(1)$ です。群やringは不要で、可換な作用モノイドで足ります。演算・mapping・コピー・hashの費用が大きい場合は加算します。座標・配列長・演算値が型に収まる入力を使ってください。

## 使い分け

密な格子は [DenseDualSegTree2D](dense_dual_segtree_2d.html)、点を先に列挙できない固定格子は [SparseDualSegTree2D](sparse_dual_segtree_2d.html) を比較します。逆元を持つ加算ならCompressedDualFenwickTree2Dも選択肢です。回帰: `tests/extra/structure/compressed_dual_segtree_2d_contract.nim`。

## バージョンと検証範囲

この例はNim 2.2.4/2.2.10のC++/refc/checkedで確認します。Nim 1.6.20は既存Monoidのimport/overload曖昧性があるため、この変更で再対応したとは扱いません。既知の同一sourceの失敗を繰り返さず、今回の例の1.6実行はSKIPとします。ライブラリ本体は変更していません。
