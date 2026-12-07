# 有向・無向を型で区別するグラフ（実験的）

有向・無向を型のparameterで分ける、通常版とは別の隣接リスト実装です。既存の実験用APIを参照するページで、新規の一般的な解答には [GraphTemplate](graph_template.html) を推奨します。

## 確認済みの最小例

```nim
import atcoder/extra/graph/graph_template_directed_undirected
var directed = initDirectedGraph[int](3)
directed.addEdge(0,1,5)
doAssert directed[0][0].dst == 1 and directed[0][0].weight == 5
var undirected = initUndirectedGraph[int](3)
undirected.addEdge(0,1,7)
doAssert undirected[0][0].dst == 1 and undirected[1][0].dst == 0
```

## APIと計算量

`initDirectedGraph[T](n)` は有向グラフ、`initUndirectedGraph[T](n)` は無向グラフを作ります。どちらも `addEdge(u,v,w)` で追加し、無向版では逆向きも追加します。重みの省略値は1です。整数頂点は `0..<n`、頂点数は非負で確保可能な大きさを使います。例で確認した無向辺は異なる2頂点間のものです。

`Graph[T,directed]` は辺の列の列です。`Edge` の `src`, `dst`, `weight` は公開され、無向版にだけ `rev` があります。`initEdge` と辺の重みによる `<` も定義されています。有向用には内部的に `int`、無向用には `void` を型タグとして使いますが、このページではタグを手書きせずコンストラクタで推論させます。

通常の隣接リストとして、構築 $O(n)$、追加は償却 $O(1)$、走査は次数に比例、記憶量 $O(n+m)$ です。無向追加の `rev` は相手の隣接列の添字を意図していますが、現行版ではその値に不具合があります。

## 互換性と制限

通常版と同名でも型と意味が異なります。通常版の `addEdge` は有向辺1本、`addBiEdge` は無向辺です。この実験版の無向 `addEdge` を通常版へ機械的に置き換えないでください。同時importで名前が衝突する場合も、通常版を選ぶかモジュールを分けます。

**逆辺添字の不具合:** 空の3頂点グラフへ辺0–1を1本追加すると、`g[1][0].rev` が正しい0ではなく1になります。逆辺を参照する処理には使わないでください。隣接先・重みの基本例の成功と、この3バージョンで再現したFAILは分けて記録しています。

配列コンストラクタもソースにありますが、旧監査で無向版のgeneric引数の不整合が記録されています。利用を推奨せず、このページでは基本コンストラクタと個別追加だけを検証しています。自己ループ・全アルゴリズムへの互換性・全てのgeneric型はこの例から認証できません。また、モジュール末尾にサンプルのグラフ生成処理があり、import時にも実行されます。互換性を保つため本体は変更していません。

辺配列から作る場合は `initGraph` に順次辺を追加します。[CSR](static_graph.html) はさらに別の構築後不変の表現です。
