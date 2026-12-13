# 多次元状態の非負重み最短路

タプルで表す状態を非負重みの遷移で探索する試作。

## 制約の再現

> **既知の不具合の再現** v0.5.3 の検証で Nim 1.6.20／2.2.4／2.2.10 は失敗しました。 座標を頂点IDへ変換でき、辺の重みが非負なら [Dijkstra](dijkstra.html) を使えます。

```nim
import atcoder/extra/graph/dijkstra_multi_dimensional
import std/[sequtils, sets, tables]

type Grid = object
  dim: (int, int)
template Weight(_: typedesc[Grid] or Grid): typedesc = int
template P(_: typedesc[Grid] or Grid): typedesc = (int, int)


iterator adj(g: Grid; distance: int; p: Grid.P): (int, Grid.P) =
  if p[0]+1 < g.dim[0]: yield (distance+2, (p[0]+1, p[1]))
  if p[1]+1 < g.dim[1]: yield (distance+1, (p[0], p[1]+1))
let dist = dijkstra(Grid(dim: (2, 3)), (0, 0), 100)
doAssert dist[1][2] == 4
```

## 仕様と使い分け

`adj(g,d,p)` は現在の距離dと状態pを受け、次の絶対距離と状態を列挙します。`dim` を持つ実装ではタプル添字の配列を使い、その他ではテーブルを使う構成です。二分ヒープを使うため、探索費用は生成した遷移とヒープへの追加回数に依存します。現行の単独例はNim 1.6.20、2.2.4、2.2.10で動作を確認しました。通常Dijkstraとの両import順はNim 2.2.4と2.2.10で確認済みです。Nim 1.6.20の通常Dijkstraに残る既存の内部FieldDefectにより、双方の呼出しができない構成があります。通常のグラフなら [Dijkstra](dijkstra.html) を使用できます。

以下は関連機能の参照先です。このページのAPIと前提が異なることがあります。 [Dijkstra](dijkstra.html)

## TupleSeq

非負の長さを並べたタプルを `TupleSeq(dimensions, initial)` に渡すと、入れ子の列を構築できます。タプルのリテラルと変数に対応し、最初の要素が最も外側の長さになります。実際に構築する要素ごとに初期化式を評価します。上記の最短路の型解決に関する制約は残っています。

```nim
import atcoder/extra/graph/dijkstra_multi_dimensional

let dimensions = (rows: 2, columns: 3)
let table = TupleSeq(dimensions, 7)
doAssert table == @[@[7, 7, 7], @[7, 7, 7]]
```
