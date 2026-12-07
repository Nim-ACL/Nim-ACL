# Topological Sort

## 何ができるか

有向グラフの入次数0の頂点を順に取り出します。DAGなら全頂点のトポロジカル順序を返します。

## 最小限の使用例

```nim
import atcoder/extra/graph/[graph_template, topological_sort]
var g = initGraph(3)
g.addEdge(0,1)
g.addEdge(1,0)
let order = g.topologicalSort()
doAssert order == @[2] # a partial prefix, not an empty failure marker
let isDag = order.len == g.len
doAssert not isDag
```

## 推奨API

`g.topologicalSort(): seq[int]` を使います。`result.len == g.len` ならDAGです。
閉路がある場合も、取り出せた頂点のprefixが非空で返ることがあります。
空seqだけを閉路の判定に使わないでください。空グラフは空のDAG順序です。

## 仕様・前提条件・計算量

頂点は0..<g.lenです。時間・追加記憶領域はO(V+E)、再帰DFSは使いません。
多重辺はそれぞれ入次数に数え、self-loopは閉路になります。非連結DAGも扱えます。
入次数0の管理はstackなので、辞書順最小の順序は保証しません。
重みは使わず、入力graphを変更しません。構築後に辺を変えたら順序は再計算してください。

## 応用・使い分け・検証

依存順のDPやスケジュールに使います。閉路を成分として扱うなら[SCC](../../scc.html)を使います。
`tests/documentation/graph_selection.nim` はDAGの辺順序と、閉路時の非空prefixを確認します。
