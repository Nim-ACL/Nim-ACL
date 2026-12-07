# 無向グラフの耳分解

DFS木と非木辺から耳を組み立て、連結成分ごとに返します。各耳の要素 `(u, i)` は頂点uの隣接配列のi番目の辺を表します。

## 最小例

```nim
import atcoder/extra/other/sliceutils
import atcoder/extra/graph/[ear_decomposition, graph_template]

var g = initGraph(3)
g.addBiEdge(0, 1, 1)
g.addBiEdge(1, 2, 1)
g.addBiEdge(2, 0, 1)
let ears = ear_decomposition(g)
doAssert ears.len == 1
doAssert ears[0].len == 1
doAssert ears[0][0].len == 3
for (u, slot) in ears[0][0]:
  doAssert g[u][slot].dst in 0..<3
```

## 仕様と使い分け

整数頂点を0から振り、逆辺番号を設定する `addBiEdge` でグラフを構築します。`sliceutils` もimportします。頂点と辺を走査する時間はO(V+E)で、DFSの深さに応じたスタックを使います。孤立頂点やサイクルを含まない成分でも成分枠は返ります。橋のIDや二辺連結成分だけが必要なら [LowLink](lowlink.html) と使い分けてください。
