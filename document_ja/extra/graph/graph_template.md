# グラフのテンプレート

> v0.5.3では重み付き辺リストの一括構築より、`initGraph` と `addEdge`／`addBiEdge` を使う例を推奨します。

有向・無向辺を追加できる隣接リストを作ります。頂点は通常 `0..<n` の整数、重みは省略すると `int` です。非整数ラベルや、関数で隣接辺を作る表現も選べます。

## 最小例

> **Nim版・構成による制約** v0.5.3 の検証で Nim 1.6.20 は失敗しました。 Nim 2.2.4／2.2.10（C++／ORC、チェック有効）では実行できました。

```nim
import atcoder/extra/graph/graph_template
var graph = initGraph(3)
graph.addEdge(0,1,3)
graph.addBiEdge(1,2,4)
doAssert graph[0][0].dst == 1 and graph[0][0].weight == 3
doAssert graph[1][0].rev == 0 and graph[2][0].rev == 0
graph.addBiEdge(2,2,9)
doAssert graph[2].len == 2 and graph[2][1].rev == 1
var values = graph.initNodeArray(-1)
values[2][] = 9
doAssert values.contains(1) and values[1][] == -1 and values[2][] == 9
```

## 推奨API

| 操作 | API | 意味 |
| --- | --- | --- |
| 整数頂点のグラフ | `initGraph(n)` / `initGraph(n, int64)` | 空の隣接リストを確保 |
| 有向辺 | `g.addEdge(u, v, w)` | `u` の隣接列へ1本追加 |
| 無向辺 | `g.addBiEdge(u, v, w)` | 通常は両向きに追加 |
| 辺の列挙 | `for e in g[u]` | `e.src`, `e.dst`, `e.weight`, `e.rev` |
| 辺配列から構築 | `initGraph` に辺を順次追加 | `addEdge`／`addBiEdge` を使う |
| 頂点ごとの作業領域 | `g.initNodeArray(defaultValue)` | 必要な添字まで伸びる領域 |

重みの既定値は1です。有効な端点を選んで順次辺を追加してください。

## 仕様・前提条件・計算量

`initGraph(n)` の構築は $O(n)$、追加は償却 $O(1)$、隣接列の走査は出次数に比例します。配列構築は $O(n+m)$、記憶量は $O(n+m)$ です。頂点数は非負で、実際に配列を確保できる大きさが必要です。`Edge[T,U]` の `T` は重み、`U` は頂点型です。`initEdge` は辺を作り、`@edge` は重みを返し、辺の `<` は重みで比較します。

`addEdge` の `rev` は通常 `-1` です。`addBiEdge` の `rev` は相手側の**隣接列内の添字**で、全グラフ共通の辺IDではありません。自己ループは1本だけ保存され、その `rev` は自分自身の添字です。多重辺は別々に保存されます。逆辺に依存するアルゴリズムには、適切な `addBiEdge` で作った表現を渡してください。直接 `g.adj` を書き換えて逆辺対応を壊さないでください。

### 非整数の頂点

`initGraph(n, id, T)` は `id: proc(u: U): int` から頂点型を推論します。`id` は有効頂点を `0..<n` へ単射に対応させ、構築・探索中に対応を変えないでください。アルゴリズムの配列型作業領域もこの対応を使います。

`initGraph(T, U)` は辞書型の隣接リストを作ります。呼び出し側で `std/tables` をimportする必要がある場合があります。

```nim
import std/tables
import atcoder/extra/graph/graph_template
var named = initGraph(int, string)
named.addEdge("start", "goal", 7)
doAssert named["start"][0].dst == "goal"
doAssert named["start"][0].weight == 7
doAssert named.len == 0
```

辞書版の `len` は発見済み頂点数を数えず0のままです。`g[u]` は未知キーなら空の隣接列を挿入します。ハッシュ・等値比較・ラベルのコピー費用が加わり、整数版の計算量をそのまま保証しません。各アルゴリズムがこの表現を受け取れるかも確認してください。

### 隣接辺を生成する関数

`initGraph(n, id, adj)` の `adj` に `proc(u:U):seq[(U,T)]`、またはclosure iteratorを渡す形式があります。`initGraph(adj)` のようにIDなしでも構築できます。その形式の `len` も0です。隣接辺は呼び出し時に生成するので `addEdge` / `addBiEdge` で変更しません。生成費用は探索の費用に加算されます。iterator版の `adj` は保存したiteratorをコピーして列挙し、`adj_by_id` は内部添字による列挙を提供します。表現ごとの列挙方法と利用側アルゴリズムの型制約を確認し、状態が探索途中で変わらないようにしてください。

### NodeArrayの注意

`a[u]` は要素へのポインタを返すため、読み書きは `a[u][]` とします。整数/ID版は初めは長さ0で、省略可能な `len` 引数で初期長を指定できます。未確保の添字までアクセスすると間を既定値で埋めます。`u in a` は**領域を確保済みか**であり、探索で訪問したかではありません。負の添字は使えません。後の拡張で確保先が変わるため、取得したポインタを拡張をまたいで保持しないでください。`ref` 等の既定値は通常の代入規則で共有され、各頂点で独立した深いコピーを作る機能ではありません。

## 使い分けと練習

通常はこのモジュールを使います。[StaticGraph](static_graph.html) は無向辺を先に集めて一度 `build()` するCSRで、`rev` は全体配列の添字です。両者を混同しないでください。[Graph facade](graph.html) は既存の主要アルゴリズムもまとめてimportします。[GraphC](graph_concept.html) は読み取り用の型制約ですが、この通常版Graphの `len` フィールドだけでは `len(g)` の条件を満たしません。詳しくはconceptの制限を参照してください。

[Dijkstra](dijkstra.html) は非負重みの最短路、[LowLink](lowlink.html) は無向グラフの橋・関節点に使います。[ABC191 E](https://atcoder.jp/contests/abc191/tasks/abc191_e) は有向グラフの各頂点に戻る最短閉路を扱う練習問題です。グラフ表現を作るだけで各アルゴリズムの前提が満たされるわけではありません。
