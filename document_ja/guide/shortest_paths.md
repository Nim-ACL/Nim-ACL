# 最短路アルゴリズムの選び方

> 下のGraph例はNim 2.2系で使用してください。Nim 1.6.20ではマクロの型解決が失敗します。

> v0.5.3では、到達性の判定には距離を使い、到達不能な頂点に `path` を呼ばないでください。

## 目的から選ぶ

| 目的 | ライブラリ | 選ぶ条件 |
|---|---|---|
| 重みなし | [dijkstra01](../extra/graph/dijkstra.html) | 重みを1としてdijkstra01を使う。O(V+E)。 |
| 重みが0または1 | [dijkstra01](../extra/graph/dijkstra.html) | dijkstra01は0/1重みと複数始点に対応。 |
| 非負重み | [Dijkstra](../extra/graph/dijkstra.html) | 負辺は契約外。距離の加算が型の範囲に収まること。 |
| 負辺を含む単一始点 | [Bellman-Ford](../extra/graph/bellman_ford.html) | 負閉路と到達不能を区別する。 |
| 全点対・小さい頂点数 | [Floyd-Warshall](../extra/graph/warshall_floyd.html) | O(V³)時間、O(V²)領域。 |
| 構築後に変更しないグラフ | [CSR / StaticGraph](../extra/graph/static_graph.html) | Graph facadeとは別にdirect importする。 |

## 前提条件と使い分け

経路復元は距離と親の情報を一緒に保持する既存APIを使います。同距離の経路が複数ある場合、辞書順最小を自動で保証するとは限りません。複数始点は初期化契約を確認し、仮想始点を追加する場合は重みを変えないようにします。

## 使用例と詳細仕様

各リンク先の最小例・型指定・計算量を参照してください。

[ライブラリ索引](../index.html)

## 距離と経路を同じ探索で求める

0/1辺の例です。非負でも0/1以外の辺があれば dijkstra を選びます。
0/1の条件は各辺の重みに掛かり、経路全体の距離は1を超えることがあります。
始点から届かない頂点は path が空になります。距離を使う前に到達可能性を確認してください。

```nim
import atcoder/extra/graph/[graph_template, dijkstra]

var g = initGraph(4)
g.add_edge(0, 1, 0)
g.add_edge(1, 2, 1)
var shortest = g.dijkstra01(0)
doAssert shortest[2] == 1
doAssert shortest.path(2) == @[0, 1, 2]
```

この経路復元例はNim 2.2系で動作確認済みです。Nim 1.6.20のC++・ORCでは型検査中のFieldDefectを確認しました。
