# 閉路の検出と復元

有向・無向グラフから閉路を一つ取り出します。見つからない場合と空グラフは `none` です。最短の閉路や全閉路の列挙ではありません。

## 最小実行例

```nim
import std/options
import atcoder/extra/graph/graph_template
import atcoder/extra/graph/cycle_detection
var directed = initGraph(4)
directed.addEdge(0, 1)
directed.addEdge(1, 2)
directed.addEdge(2, 0)
let cycle = directed.cycleDetection()
doAssert cycle.isSome and cycle.get.len == 3
let edges = cycle.get
for i in 0..<edges.len:
  doAssert edges[i].dst == edges[(i+1) mod edges.len].src
```

## 推奨API

`cycleDetection(g)` は有向辺をたどり、`Option[seq[Edge]]` を返します。辺列は巡回順につながり、最後の辺から最初へ戻ります。始点・向き・同点の場合にどの閉路を選ぶかには依存しないでください。

無向グラフは `addBiEdge` で構築して `cycleDetectionUndirected(g)` を使います。片方向の辺を二本手動で追加するだけでは、親辺を飛ばすために必要な `rev` の対応を作れません。次は平行辺からなる長さ2の閉路です。

```nim
var undirected = initGraph(2)
undirected.addBiEdge(0, 1)
undirected.addBiEdge(0, 1)
doAssert undirected.cycleDetectionUndirected().get.len == 2
```

## 前提条件・計算量

ここでの例は、頂点が `0..<g.len` の隣接列Graphです。すべての辺の端点をその範囲に置きます。自己ループ・多重辺も扱い、辺の重みは判定に使いません。各非連結成分を調べます。探索中にグラフを変更しないでください。

隣接列を一巡する時間は O(V+E)、補助配列・再帰スタックは O(V) です。返す辺列は O(閉路長)。再帰DFSなので、深いグラフには実行環境のスタック上限があります。暗黙Graphの辺生成費用をこの時間へ含めた認証ではありません。

入力は変更しません。結果の辺にユーザー定義の参照型payloadを使う場合は通常のNimの共有に従い、deep cloneを約束しません。

## 使い分け・検証

頂点の順序だけが必要なら[トポロジカルソート](topological_sort.html)、強連結成分単位で調べるなら[SCC](../../scc.html)を使います。[Graph](graph_template.html)の有向・無向の構築方法も参照してください。

最小例・空グラフ・平行辺の例を3バージョンで実行します。既存回帰は `tests/test_extra_graph_structural.nim`。局所例の成功はオンラインジャッジでの新規ACを意味しません。
