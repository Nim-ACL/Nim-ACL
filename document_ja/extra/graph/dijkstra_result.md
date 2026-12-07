# Dijkstra Result：距離と経路復元

非負重みの最短距離と到達済み頂点の経路を検索結果から取得します。

## 最小実行例

```nim
import atcoder/extra/graph/[graph_template, dijkstra]
var g = initGraph(3)
g.addEdge(0, 1, 2)
g.addEdge(1, 2, 3)
var shortest = g.dijkstra(0)
doAssert shortest[2] == 5
doAssert shortest.path(2) == @[0, 1, 2]
```

## 前提条件・使い分け

距離が有限のときだけ `path(v)` を呼びます。v0.5.3の `contains(v)` は内部の格納を調べます。到達不能な頂点も格納されるため、到達性は距離と `T.inf` の比較で判断してください。復元は経路長に線形です。[Dijkstra](dijkstra.html)
