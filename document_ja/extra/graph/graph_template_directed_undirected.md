# 有向・無向を型で区別するグラフ（実験的）

有向・無向を型のparameterで分ける、通常版とは別の隣接リスト実装です。既存の実験用APIを参照するページで、新規の一般的な解答には [GraphTemplate](graph_template.html) を推奨します。

## 確認済みの最小例

```nim
import atcoder/extra/graph/graph_template_directed_undirected
var directed = initDirectedGraph[int](3)
directed.addEdge(0,1,5)
doAssert directed[0][0].dst == 1 and directed[0][0].weight == 5
let undirected = initUndirectedGraph[int](3, @[0, 1], @[1, 1], @[7, 9])
doAssert undirected[0][0].dst == 1 and undirected[1][0].dst == 0
for u, edges in undirected:
  for i, edge in edges:
    let reverse = undirected[edge.dst][edge.rev]
    doAssert reverse.dst == u and reverse.rev == i and reverse.weight == edge.weight
```

## APIと計算量

`initDirectedGraph[T](n)` は有向グラフ、`initUndirectedGraph[T](n)` は無向グラフを作ります。どちらも `addEdge(u,v,w)` で追加し、無向版では逆向きも追加します。重みの省略値は1です。整数頂点は `0..<n`、頂点数は非負で確保可能な大きさを使います。無向の配列コンストラクタは同じ長さの始点・終点配列を受け取り、重み配列を指定する場合も同じ長さにします。

`Graph[T,directed]` は辺の列の列です。`Edge` の `src`, `dst`, `weight` は公開され、無向版にだけ `rev` があります。`initEdge` と辺の重みによる `<` も定義されています。有向用には内部的に `int`、無向用には `void` を型タグとして使いますが、このページではタグを手書きせずコンストラクタで推論させます。

通常の隣接リストとして、構築 $O(n)$、追加は償却 $O(1)$、走査は次数に比例、記憶量 $O(n+m)$ です。無向辺の `rev` は逆辺を指し、逆辺の `rev` から元の辺に戻れます。自己ループでは同じ隣接列の異なる2要素を使います。配列からの構築は辺の入力順を保ち $O(n+m)$ です。

## 互換性と制限

通常版と同名でも型と意味が異なります。通常版の `addEdge` は有向辺1本、`addBiEdge` は無向辺です。この実験版の無向 `addEdge` を通常版へ機械的に置き換えないでください。同時importで名前が衝突する場合も、通常版を選ぶかモジュールを分けます。

[CSR](static_graph.html) はさらに別の構築後不変の表現です。
