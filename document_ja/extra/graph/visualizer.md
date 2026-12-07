# グラフのブラウザ表示

頂点・辺・重みをHTMLに書き、ブラウザでグラフを表示する。

## 最小例

```nim
import atcoder/extra/graph/[graph_template, visualizer]

proc showGraph() =
  var g = initGraph(2)
  g.addEdge(0, 1, 3)
  visualize(g, @["start", "goal"])
showGraph()
```

## 仕様と使い分け

`visualize(g, labels, base)` は `graph.html` を生成し既定のブラウザを呼び出します。ラベルを指定するなら頂点数と同じ長さにし、JavaScript文字列に直接入るため単純な固定ラベルを使います。無向辺は同じ端点をまとめます。HTML作成は頂点数・辺数とラベル長に比例し、表示時にはvis-networkの読み込みが必要です。例のHTML生成はブラウザ呼び出しをスタブ化して確認しました。PDFが必要なら [Graphviz](graphviz.html) を参照してください。
