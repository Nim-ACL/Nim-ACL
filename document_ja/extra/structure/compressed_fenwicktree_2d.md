# CompressedFenwickTree2D

更新点をすべて事前登録し、座標圧縮したFenwickで点加算・矩形和を処理します。点は(x,y)、四端点は(xLeft,xRight,yLeft,yRight)で半開矩形です。未知の点へオンライン追加する構造ではありません。重複登録は正規化され、空の登録集合も有効です。

CommutativeGroupが必要です。`initCompressedFenwickTree2D(points,Group)`またはbuilderのaddPoint/registerPoint/addPoints→buildで構築します。`containsPoint`、`pointCount`、`add`、`prefixSum`、`sum`、`get`/`[]`、`allSum`を提供します。更新は登録済みの座標だけで、queryの境界は任意の順序付き整数です。

P登録点に対して構築はO(P log²(P+1))以下、領域O(P log(P+1))、通常の更新/照会はO(log²(P+1))。単位元・結合則・逆元だけでなく、分割順に依存しない可換性を利用者が保証します。compilerは代数公理を証明しません。一般の集約・点代入が必要ならCompressedSegTree2Dを選びます。

## 最小例

> **Nim版・構成による制約** v0.5.3 の検証で Nim 1.6.20 は失敗しました。 Nim 2.2.4／2.2.10（C++／ORC、チェック有効）では実行できました。

```nim
import atcoder/extra/structure/compressed_fenwicktree_2d
import atcoder/extra/monoid/monoid
proc plus(a, b: int64): int64 = a + b
proc zero(): int64 = 0
proc negate(a: int64): int64 = -a
type Sum = CommutativeGroupOf(int64, plus, zero, negate)
var tree = initCompressedFenwickTree2D(@[(x: 1, y: 2), (x: 3, y: 4)], Sum)
tree.add(1, 2, 7'i64)
doAssert tree.sum(0, 3, 0, 4) == 7
doAssert tree.get(1, 2) == 7
```

## 使い分け・検証

[区間クエリの選択ガイド](../../guide/range_queries.html)と`tests/extra/structure/compressed_fenwicktree_2d_contract.nim`を参照してください。既存の正当性結果はsource同一性を確認して再利用し、Library Checkerでの新しいACとは扱いません。

このfactory例のNim1.6は既知のMonoid overload/typedesc非対応のためSKIPし、過去のFAILを保持します。本体・Nim1.6用候補はここでは変更していません。


## 従来の詳細な宣言・説明

## 既存の詳細リファレンス

## 概要

`CompressedFenwickTree2D` は、事前に登録した疎な二次元座標に対して、
オンラインの一点加算と矩形和を行う二次元 Fenwick tree です。

使用する座標は初期化時にすべて登録します。構築後に未知の座標を追加する
fully dynamic な構造ではありません。

## Import

> **Nim版・構成による制約** v0.5.3 の検証で Nim 1.6.20 は失敗しました。 Nim 2.2.4／2.2.10（C++／ORC、チェック有効）では実行できました。

```nim
import atcoder/extra/structure/compressed_fenwicktree_2d
```

## 代数的要件

任意の矩形を四つの prefix 値から復元するため、値の演算には
**可換群 (commutative group)** を要求します。単位元、結合則、逆元に加えて、
二次元分割順序に依存しない可換性を呼び出し側の contract として与えます。

## 座標と矩形

- 座標順は常に `(x, y)` です。
- 矩形は半開区間 `[x1, x2) × [y1, y2)` です。
- 四整数形式の引数順は `x1, x2, y1, y2` です。
- 更新対象の点は初期化時に登録されていなければなりません。
- 登録点の重複は内部の座標構築時に正規化されます。
- 空の登録集合も有効です。

## 操作

- `add`: 登録済み座標 `(x, y)` の値に差分を加えます。
- `prefixSum`: 原点側の半開矩形に対する累積値を返します。
- `sum`: 半開矩形 `[x1, x2) × [y1, y2)` の値を返します。
- `get`: 一点の現在値を返します。
- `allSum`: 登録空間全体の値を返します。

## 公開 API

```nim
    CompressedFenwickPoint2D* =

    CompressedFenwickTree2DBuilder* =

  proc initCompressedFenwickTree2D*[
      CG: CommutativeGroup
  ](
      points:
        openArray[
          CompressedFenwickPoint2D
        ],
      _: typedesc[CG]
  ): CompressedFenwickTree2D[CG] =

  proc initCompressedFenwickTree2DBuilder*():

  proc addPoint*(
      builder:
        var CompressedFenwickTree2DBuilder,
      x,
      y: int
  ) =

  proc registerPoint*(
      builder:
        var CompressedFenwickTree2DBuilder,
      x,
      y: int
  ) {.inline.} =

  proc addPoints*(
      builder:
        var CompressedFenwickTree2DBuilder,
      points:
        openArray[
          CompressedFenwickPoint2D
        ]
  ) =

  proc build*[
      CG: CommutativeGroup
  ](
      builder:
        CompressedFenwickTree2DBuilder,
      _: typedesc[CG]
  ): CompressedFenwickTree2D[CG] =

  proc containsPoint*[
      CG: CommutativeGroup
  ](
      tree:
        CompressedFenwickTree2D[CG],
      x,
      y: int
  ): bool {.inline.} =

  proc pointCount*[
      CG: CommutativeGroup
  ](
      tree:
        CompressedFenwickTree2D[CG]
  ): int {.inline.} =

  proc add*[
      CG: CommutativeGroup
  ](
      tree:
        var CompressedFenwickTree2D[CG],
      x,
      y: int,
      delta:
        CG.value_type
  ) =

  proc prefixSum*[
      CG: CommutativeGroup
  ](
      tree:
        CompressedFenwickTree2D[CG],
      xRight,
      yRight: int
  ): CG.value_type =

  proc sum*[
      CG: CommutativeGroup
  ](
      tree:
        CompressedFenwickTree2D[CG],
      xLeft,
      xRight,
      yLeft,
      yRight: int
  ): CG.value_type =

  proc get*[
      CG: CommutativeGroup
  ](
      tree:
        CompressedFenwickTree2D[CG],
      x,
      y: int
  ): CG.value_type =

  proc allSum*[
      CG: CommutativeGroup
  ](
      tree:
        CompressedFenwickTree2D[CG]
  ): CG.value_type {.inline.} =

  proc `[]`*[
      CG: CommutativeGroup
  ](
      tree:
        CompressedFenwickTree2D[CG],
      x,
      y: int
  ): CG.value_type {.inline.} =
```

## 計算量

登録点数を `P` とすると、通常の一点更新、prefix query、矩形 query は
圧縮された各軸に対して対数時間で動作し、典型的には `O(log² P)` です。
内部メモリは各 Fenwick node が保持する圧縮済み `y` 座標列と値配列の総和です。

## 注意

この構造は一点加算・矩形和用です。一般の segment-tree interface が必要な場合は
`CompressedSegTree2D` を使用してください。
