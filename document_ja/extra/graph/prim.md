# Prim：始点成分の最小全域木

## 何ができるか

無向グラフの指定始点から到達できる成分の最小全域木を求めます。
非連結グラフの他成分を自動で処理しません。

## 最小限の使用例

```nim
import atcoder/extra/graph/[graph_template, kruskal, prim]
var g = initGraph(5)
for edge in [(0,1,4),(0,1,2),(1,2,-1),(0,2,7),(1,1,-100),(3,4,5)]:
  g.addBiEdge(edge[0],edge[1],edge[2])
let (forestCost, forestEdges) = g.kruskal()
let (componentCost, componentEdges) = g.prim(0)
doAssert forestCost == 6 and forestEdges.len == 3
doAssert componentCost == 1 and componentEdges.len == 2
```

## 推奨API

`let (cost, edges) = g.prim(s=0)` でコストと採用辺を受け取ります。
始点だけの孤立成分なら0・空の辺列です。全グラフの森には[Kruskal](kruskal.html)を選びます。

## 仕様・前提条件・計算量

非空の無向GraphTemplate、0..<g.lenの整数頂点、有効な始点が必要です。
空グラフへ既定始点0を渡す契約ではありません。負辺と多重辺を扱い、self-loopは選ばれません。
重みは比較・加算と0構築ができ、合計が型に収まる必要があります。NaN等は使いません。

この実装は辺をheapへ入れます。成分内の格納arc数をAとすると
O(V + A log(A+1)) 時間、O(V+A) 記憶領域です。多重辺を許すため、decrease-key版の
O(E log V)と無条件に同一視しません。選ばれる同重み辺の組・順序は未指定です。
返り値は新しい隣接表ではなく、元の辺の値のseqです。

## 応用・検証

連結グラフのMST、または一つの成分だけが必要な場合に使います。
`tests/documentation/graph_selection.nim` と保存済みGraph Phase1のMST oracleを参照してください。
