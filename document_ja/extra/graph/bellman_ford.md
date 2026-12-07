# Bellman–Ford法

負辺を含むグラフの最短距離と、始点から到達可能な負閉路の影響を調べます。

## 最小例

```nim
import atcoder/extra/graph/[graph_template, bellman_ford]
import atcoder/extra/other/inf
var g = initGraph(5)
g.addEdge(0, 1, 1)
g.addEdge(1, 2, -2)
g.addEdge(2, 3, 3)
let d = g.bellman_ford(0)
doAssert not d.negative_cycle
doAssert d[2] == -1 and d[3] == 2
doAssert d.path(3) == @[0, 1, 2, 3]
doAssert d[4] == int.inf

```

## APIと境界

`bellman_ford(g,s)`のsは単一始点または始点のseqです。`d[v]` / 公開`d.dist`が距離、`d.prev`は前頂点の**seqフィールド**です。`d.prev(v)`というメソッドではありません。`d.negative_cycle`は始点から到達できる負閉路を検出したかを表します。

未到達は`T.inf`、到達できる負閉路から影響を受ける頂点は`-T.inf`です。到達不能な成分の負閉路は検出対象外です。例では整数頂点と明示的な隣接リストを使います。genericなGraphという型制約だけで、全ての暗黙/非整数頂点形式の負閉路伝播まで保証するものではありません。

`path(t)`は前頂点を辿る旧APIです。**有限距離で到達でき、前頂点が始点まで辿れる場合だけ**呼んでください。未到達について空pathを返す実装ではなく、負閉路上では停止しない可能性があります。DijkstraResultの安全な未到達path契約と混同しないでください。

辺重みの加算と番兵を含む中間値が型に収まり、有限距離の絶対値が番兵未満である必要があります。各V回の全頂点・全隣接走査を行うため、時間O(V(V+E))、結果領域O(V)。負閉路検出時も伝播の全走査を追加します。通常の連結入力ではO(VE)と表すこともできます。

非負辺だけなら[Dijkstra](dijkstra.html)、全点対なら[Warshall–Floyd](warshall_floyd.html)を選びます。
