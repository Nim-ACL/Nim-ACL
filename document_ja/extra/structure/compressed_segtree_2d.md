
# CompressedSegTree2D

`CompressedSegTree2D` は、あらかじめ登録した二次元座標に対して点更新と矩形積を行う、座標圧縮型の二次元セグメント木です。

## 最小実行例

> **Nim版・構成による制約** v0.5.3 の検証で Nim 1.6.20 は失敗しました。 Nim 2.2.4／2.2.10（C++／ORC、チェック有効）では実行できました。

```nim
import atcoder/extra/structure/compressed_segtree_2d
proc plus(a, b: int): int = a + b
proc zero(): int = 0
type Sum = CommutativeMonoidOf(int, plus, zero)
var tree = initCompressedSegTree2D(@[(x: -5, y: 2), (x: 8, y: 2)], Sum)
tree.set(-5, 2, 4)
tree.combineAt(8, 2, 7)
doAssert tree.prod(-10, 9, 0, 3) == 11
tree.set(-5, 2, 1)
doAssert tree.allProd() == 8
doAssert tree.pointCount == 2
doAssert not tree.containsPoint(0, 2)
```

## import

> **Nim版・構成による制約** v0.5.3 の検証で Nim 1.6.20 は失敗しました。 Nim 2.2.4／2.2.10（C++／ORC、チェック有効）では実行できました。

```nim
import atcoder/extra/structure/compressed_segtree_2d
```

## 可換モノイド

矩形queryは複数の内部nodeへ分解され、非可換演算について外部から観測できる固定順序を保証しません。そのため、演算には可換モノイドを指定します。

```nim
proc addInt(a, b: int): int =
  a + b

proc zeroInt(): int =
  0

type
  CommutativeSum =
    CommutativeMonoidOf(
      int,
      addInt,
      zeroInt,
    )
```

可換性はcompilerが証明するものではなく、利用者が保証する代数的な契約です。

## 構築

更新する可能性のある座標をすべて登録してから構築します。同じ座標を複数回指定しても一つにまとめられます。

```nim
var tree =
  initCompressedSegTree2D(
    @[
      (x: 0, y: 0),
      (x: 1, y: 3),
      (x: 4, y: 2),
    ],
    CommutativeSum,
  )
```

座標を段階的に集める場合はbuilderも使用できます。

```nim
var builder =
  initCompressedSegTree2DBuilder()

builder.addPoint(0, 0)
builder.registerPoint(1, 3)

builder.addPoints(@[
  (x: 4, y: 2),
])

var tree =
  builder.build(
    CommutativeSum
  )
```

## 点操作

```nim
tree.set(0, 0, 10)
tree.combineAt(0, 0, 7)

doAssert tree.get(0, 0) == 17
doAssert tree[0, 0] == 17

tree[0, 0] = 5
```

- `set(x, y, value)` は値を置き換えます。
- `combineAt(x, y, value)` は `op(current, value)` で更新します。
- `get(x, y)` は現在値を返します。
- `containsPoint(x, y)` は登録済み座標か判定します。
- `pointCount` は異なる登録座標対の個数を返します。

同じ `y` を持つ異なる `x` が存在しても、`set` は子から祖先を再計算するため、別の点の寄与を上書きしません。

## 矩形積

```nim
let answer =
  tree.prod(
    xLeft,
    xRight,
    yLeft,
    yRight,
  )
```

対象は半開矩形

```text
[xLeft, xRight) × [yLeft, yRight)
```

です。空矩形では単位元を返します。全登録点の積は `allProd` で取得します。

## 計算量

入力座標対の個数を `N` とします（重複も含みます）。各祖先nodeのy列を個別にsortする現在の実装に合わせた最悪計算量です。

| 操作 | 計算量 |
|---|---:|
| 構築 | `O(N log²(N+1))` |
| `set` | `O(log^2 N)` |
| `combineAt` | `O(log^2 N)` |
| `get` | `O(log N)` |
| `prod` | `O(log^2 N)` |
| `allProd` | `O(1)` |

メモリ使用量は `O(N log(N+1))` です。

## 前提条件・使い分け

構築後に未登録の座標へset/combineAt/getはできません。containsPointで確認します。queryの矩形端点は登録座標と一致する必要がなく、負の座標も扱えます。現在のprodは逆転した区間も空として単位元を返します。公開xs/ys/segtを直接書き換えると内部の対応が壊れます。

密な格子には[DenseSegTree2D](dense_segtree_2d.html)、未登録位置へ逐次更新したい場合は[SparseSegTree2D](sparse_segtree_2d.html)を比較します。builderに点を追加しても既存treeの構造は変わらず、新しいbuildが必要です。CMの法則、整数演算の範囲、payloadのコピー費用は利用者が確認します。

Nim 1.6.20では既存Monoid依存のimportにoverload曖昧性があります。契約回帰は`tests/extra/structure/compressed_segtree_2d_contract.nim`です。Library CheckerのPoint Add Rectangle Sum等は関連する練習問題で、当ページの例の実行をOJ認証とは扱いません。
