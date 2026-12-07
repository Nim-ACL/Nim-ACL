# LowLink：関節点と橋

## 何ができるか

無向グラフの関節点と橋を列挙します。GraphTemplateの既存APIは、共有の反復low-link実装を使います。

## 最小限の使用例

```nim
import atcoder/extra/graph/[graph_template, lowlink]
var g = initGraph(5)
for edge in [(0,1),(1,2),(2,0),(2,3),(3,4),(3,4),(1,1)]:
  g.addBiEdge(edge[0],edge[1])
let cuts = g.LowLink()
doAssert cuts.articulation.len == 2
doAssert 2 in cuts.articulation and 3 in cuts.articulation
doAssert cuts.bridge.len == 1
```

## 推奨API

`g.LowLink()` は `(articulation: seq[int], bridge: seq[(int,int)])` を返します。
関節点は頂点番号、橋は端点の組です。永続的な辺IDの返り値ではありません。
結果は昇順とは限らず、無向辺の向きに意味を持たせないでください。

## 仕様・前提条件・計算量

頂点が0..<g.lenの無向GraphTemplateを使います。通常は `addBiEdge` で構築します。
手動で有向arcを入れる場合も、自己ループ以外は両方向の本数を対応させる必要があります。
一方向だけの入力はこのAPIの有効な無向表現ではありません。

非連結グラフと多重辺に対応します。GraphTemplateのself-loopは橋・関節点に影響しないため
adapterで除外します。一方、専用 `UndirectedGraph.addEdge` はself-loopを拒否する別契約です。
`rev == -1` の対応arcも端点から組にします。共有coreはparentの頂点全体でなくparent edgeだけを飛ばします。

時間・追加記憶領域はO(V+E)です。端点を組にするtableは通常のhash-table費用を仮定します。
coreは明示stackによる反復DFSで、このAPIの探索に再帰DFSの深さ制約を追加しません。
空グラフは空の結果です。辺重みは判定に使いません。

## 応用・使い分け・練習

二重連結成分や辺ID付きの分解には[Undirected Decomposition](undirected_decomposition.html)を使います。
[SCC](../../scc.html)は有向グラフの強連結成分で別の問題です。
GraphTemplateと専用無向表現を無理に一つの型へ統一しません。

`tests/documentation/graph_selection.nim` と保存済みGraph Phase1の独立oracleを参照してください。
新しい使用例検証と、過去に完了した全体監査を区別します。
