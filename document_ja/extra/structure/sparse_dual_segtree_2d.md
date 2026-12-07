# 巨大な固定格子の矩形作用・一点取得

座標を先に登録せず、固定した巨大な `(height,width)` の格子に矩形更新を追加します。必要な領域だけ節を確保します。密な配列を用意する方式とは異なります。

## 最小例

> **Nim版・構成による制約** v0.5.3 の検証で Nim 1.6.20 は失敗しました。 Nim 2.2.4／2.2.10（C++／ORC、チェック有効）では実行できました。

```nim
import atcoder/extra/structure/sparse_dual_segtree_2d
import atcoder/extra/monoid/monoid
proc plus(a,b:int64):int64 = a+b
proc zero():int64 = 0
type Sum = CommutativeMonoidOf(int64,plus,zero)
var tree = initSparseDualSegTree2D(1_000_000,1_000_000,Sum)
tree.apply(4,8,900,1000,7'i64)
tree.apply(5,6,950,951, -2'i64)
doAssert tree[5,950]==5 and tree[4,899]==0
```

## APIと代数契約

`initSparseDualSegTree2D(height,width,CM)` で構築し、`apply(rowLeft,rowRight,colLeft,colRight,value)` で左閉右開の矩形へ更新値を合成します。`get(row,col)` / `tree[row,col]` はそこに合成された値を返します。`height()` / `width()` は固定寸法です。独立した値S・MapperのAPIではなく、更新値と取得値は共に `CM.value_type` です。初期値は `CM.e()`。

CMは可換モノイドで、逆元や冪等性は不要です。二次元の経路からtagを合成する順序に依存しない必要があります。非可換な更新列の時系列を保つ構造としては使えません。

## 境界と保存

負の寸法はValueError、範囲外の点・逆転または範囲外の矩形はIndexDefectです。端点は `0<=begin<=end<=dimension` を守ります。空更新は何も確保しません。未更新の有効な点は単位元です。読み取りは保存済み節を増やしませんが、一時コピー費用は別です。寸法・内部添字・演算値を型に収めます。通常の値コピーはref payloadの独立snapshotではありません。

## 計算量の注意

木の節訪問は $O(\log(H+1)\log(W+1))$。U回の更新で保存する節数の上界は $O(1+U\log(H+1)\log(W+1))$ です。ただし現行 `readPayload` は列arenaを値で返し、更新・取得でそのseq全体をコピーする経路があります。**実行時間に無条件の対数上界を付けません。** 訪問した各行節の列arenaのコピー費用を加えて評価してください。型・コンパイラ・最適化により実際のcopyは変わり、正式時間・RSSは別の測定です。

## 使い分け・診断

更新点を先に登録できるなら [CompressedDualSegTree2D](compressed_dual_segtree_2d.html)、小さい格子なら [DenseDualSegTree2D](dense_dual_segtree_2d.html) が候補です。点追加・矩形集約の [SparseSegTree2D](sparse_segtree_2d.html) とは操作の向きが違います。

回帰: `tests/extra/structure/sparse_dual_segtree_2d_contract.nim`。`naclSparseDualSegTree2DContract` 定義時にだけ節数診断の `debugOuterNodeCount` / `debugTotalInnerNodeCount` が公開されます。sourceのtemporary表記を理由に、他の安定APIと同じ凍結認証を推定しません。既存のexportを説明するもので、今回の新規API採用ではありません。

## バージョンと検証範囲

この例はNim 2.2.4/2.2.10のC++/refc/checkedで確認します。Nim 1.6.20は既存Monoidのimport/overload曖昧性があるため、この変更で再対応したとは扱いません。既知の同一sourceの失敗を繰り返さず、今回の例の1.6実行はSKIPとします。ライブラリ本体は変更していません。

コピーhookを持つ係数で、Nim 2.2.4/2.2.10・C++/refc/checkedの一点取得を確認しました。1・8・64点相当の区間更新後のコピーは22・40・205回です。これはそのfixtureの診断値で、正式な時間・RSS測定や全型のコピー回数保証ではありません。
