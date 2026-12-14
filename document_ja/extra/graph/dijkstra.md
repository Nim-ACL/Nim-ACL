# Dijkstra法と0–1 BFS

> v0.5.3では、到達性の判定には距離を使い、到達不能な頂点に `path` を呼ばないでください。

非負重みの最短距離と、同じ探索結果からの経路復元を行います。複数始点も利用できます。

## 最小例

> **Nim版・構成による制約** v0.5.3 の検証で Nim 1.6.20 は失敗しました。 Nim 2.2.4／2.2.10（C++／ORC、チェック有効）では実行できました。

```nim
import atcoder/extra/graph/[graph_template, dijkstra]
import atcoder/extra/other/inf
var g = initGraph(5)
g.addEdge(0, 1, 2)
g.addEdge(1, 2, 1)
g.addEdge(2, 3, 1)
g.addEdge(0, 2, 5)
var d = g.dijkstra(0)
doAssert d[3] == 4
doAssert d.path(3) == @[0, 1, 2, 3]
doAssert d[4] == int.inf
var multiple = g.dijkstra(@[0, 3])
doAssert multiple[3] == 0

```

## 推奨API

`var d = g.dijkstra(s)`は二分heap、`var d = g.dijkstra01(s)`はdequeによる0–1 BFSです。sは単一頂点または頂点のseqで、複数始点はすべて距離0になります。上の例は0始まりの明示的な整数頂点グラフです。通常Dijkstraのgと、結果の距離・経路にアクセスするdはvarにします。

`d[v]`は距離、`d.prev(v)`は前頂点、`d.path(v)`は頂点列です。到達不能の距離は重み型の `T.inf` です。有限距離の場合だけ `path` を呼びます。始点自身のpathは1頂点。前頂点の未設定値と、到達済み始点の自己参照を区別してください。詳細は[DijkstraResult](dijkstra_result.html)へ。同距離の経路の辞書順や辺IDは保証しません。

## 前提と計算量

通常Dijkstraは非負辺、0–1 BFSは重み0または1だけが有効です。距離の加算が型に収まり、有限の答えが`T.inf`より小さい必要があります。空グラフに有効な始点はありません。負辺は[Bellman–Ford](bellman_ford.html)、全点対は[Warshall–Floyd](warshall_floyd.html)を選びます。

明示的なグラフでV頂点・E隣接辺とすると、単一始点のheap版はO(V + E log(E+1))時間、距離とheapにO(V+E)領域です。始点seqの長さをKとする一般の場合はO(V + (E+K) log(E+K+1))時間・O(V+E+K)領域です。多重辺や重複始点のqueue要素も数えます。0–1 BFSはO(V+E+K)。暗黙グラフでは隣接生成・hash・ID変換の費用も加わります。

Radix Heap版は別module[dijkstra_radix_heap](dijkstra_radix_heap.html)です。このimportだけで利用できる関数とは説明していません。最短路の選び方は[ガイド](../../guide/shortest_paths.html)へ。

多次元版の単独利用はNim 1.6.20で確認済みです。同版の通常ヒープDijkstraでは既存のコンパイラ内部FieldDefectが残り、双方を呼び出す場合にも影響します。
