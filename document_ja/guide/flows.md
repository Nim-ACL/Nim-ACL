# 最大流・最小費用流の選び方

| 問題 | 選択 | 入力の違い |
|---|---|---|
| 始点から終点へ最大量を運ぶ | [最大流](../maxflow.html) | 辺の上限容量。費用なし。 |
| 送った量に対する最小費用を知りたい | [ACL互換の最小費用流](../mincostflow.html) | 始点・終点を指定し、辺の費用は非負。slope で流量と費用の折れ点を得る。 |
| 複数拠点の固定された需給を満たす | [B-flow](../extra/graph/bflow.html) | 頂点ごとの供給・需要と、辺ごとの下限・上限・単価。実行可否と総費用を返す。 |
| 需給付きで費用の返却型を選ぶ | [費用スケーリング](../extra/graph/mcf_costscaling.html) | solveAs で返却費用型を指定できる。 |

固定量2を単価4で送る例です。下限1の分も総費用に含まれます。

```nim
import atcoder/extra/graph/bflow

var g = initBFlow[int, int](2)
g.addSupply(0, 2)
g.addDemand(1, 2)
g.addEdge(0, 1, 1, 3, 4)
doAssert g.solve() == (true, 8)
```

このB-flowの初期化例はNim 2.2系で動作確認済みです。Nim 1.6.20では費用スケーリング側の型引数解決が失敗します。
