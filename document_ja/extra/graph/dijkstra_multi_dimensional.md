# 多次元状態の非負重み最短路

タプルで表す状態を非負重みの遷移で探索する試作。

## 制約の再現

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

`adj(g,d,p)` は現在の距離dと状態pを受け、次の絶対距離と状態を列挙します。`dim` を持つ実装ではタプル添字の配列を使い、その他ではテーブルを使う構成です。二分ヒープを使うため、探索費用は生成した遷移とヒープへの追加回数に依存します。掲載の独立した型定義は3版とも型制約の解決で失敗しました。通常のグラフなら [Dijkstra](dijkstra.html) を使用できます。

以下は関連機能の参照先です。このページのAPIと前提が異なることがあります。 [Dijkstra](dijkstra.html)
