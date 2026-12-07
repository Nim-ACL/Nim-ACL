# GraphC：読み取り用グラフの型制約

整数頂点の隣接辺を列挙するgeneric手続きを、特定の保存形式に固定せず書くためのconceptです。グラフを構築したり変換したりする機能はありません。

## 最小例

```nim
import atcoder/extra/graph/[graph_concept, static_graph]
proc arcCount[G:GraphC](graph:G):int =
  for u in 0..<graph.len:
    for edge in graph[u]:inc result
var compact=initStaticGraph[int](3)
compact.addBiEdge(0,1)
compact.addBiEdge(1,2)
compact.build()
doAssert arcCount(compact)==4
```

## 公開APIと条件

`GraphC` が要求するのは、`len(g)` が `int`、整数 `u` について `for e in g[u]` が書けること、`e.dst` が `int`、`e.weight` の型が `g.T` であることです。辺の始点・逆辺・更新API・連結性・重みの符号・頂点添字の正しさまでは保証しません。`len` に基づき全頂点を走査する例では、`0..<len(g)` が有効頂点集合である必要があります。

concept自体に実行時の処理や追加の記憶領域はありません。例の `arcCount` は整数隣接リストと構築済みCSRで $O(n+a)$、追加領域 $O(1)$ です。ここで $a$ は保存された有向arc数で、CSRの無向辺1本は2arcです。

## 使い分け

上例は構築済み [StaticGraph](static_graph.html) で確認しています。通常の [GraphTemplate](graph_template.html) は `len` フィールドを持ちますが、現行版には対応する `len(g)` 手続きがなく、そのままではこのconceptを満たしません。二つの保存形式が無条件に同じconceptへ適合するという意味ではありません。ただし、既存アルゴリズムの引数が具体的な `Graph` 型等を要求している場合、`GraphC` を満たすだけでは渡せません。辞書ラベルや生成型の表現まで自動的に互換にする仕組みではありません。型ごとの `rev` の意味も変換しません。

汎用化が不要なら、通常の `proc` と具体的なグラフ型でも十分です。[グラフの選択ガイド](graph.html) も参照してください。
