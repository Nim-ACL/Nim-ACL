# Kruskal：最小全域森

## 何ができるか

無向グラフの全連結成分について最小全域森を求めます。非連結でも全成分を処理します。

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

`let (cost, edges) = g.kruskal()` は重みの合計と採用辺のseqを返します。
N頂点・C成分なら辺数はN-Cです。返るEdgeは元の隣接表の値で、新しいGraphではありません。
同じ最小重みの森が複数ある場合、選ばれる辺の組や順序は固定しません。

## 仕様・前提条件・計算量

0..<g.lenの整数頂点を持つ無向GraphTemplateを使います。通常は `addBiEdge` で構築します。
重み型は0から構築でき、比較・加算できる必要があります。整数の合計が型に収まること、
浮動小数ならNaN等を含まない順序のある重みを使うことが前提です。

負辺、多重辺、self-loopに対応し、self-loopは選ばれません。空グラフはコスト0・空の辺列です。
格納arc数をAとするとsortにO(A log(A+1))、DSUにO(A alpha(V))、記憶領域O(V+A)です。
無向辺を2arcで保存する表現ではA=2Eです。重みを変更したら再計算します。

## 使い分け・検証

[Prim](prim.html)は指定始点の成分だけを返します。有向最小全域木は別の問題です。
`tests/documentation/graph_selection.nim` は非連結、負辺、並行辺、self-loop、空入力を確認し、
全辺部分集合を使う過去のGraph Phase1 MST oracleも保持しています。

<!-- NIM_ACL_JAPANESE_FACADE_V1 -->
[日本語API `最小全域木`](../ja/graph/最小全域木.html)も同じ最小全域森を返します。
<!-- /NIM_ACL_JAPANESE_FACADE_V1 -->
