# Graphvizでのグラフ描画

デバッグ時にグラフをDOTへ書き出し、PDFに変換する。

## 最小例

```nim
import atcoder/extra/graph/[graph_template, graphviz]

const DEBUG = true
proc saveGraph() =
  var g = initGraph(2)
  g.addEdge(0, 1, 3)
  graphviz(g, "graph.pdf")
saveGraph()
```

## 仕様と使い分け

DEBUGをtrueにしたときだけ `graphviz(g,fname,base)` が作動します。頂点・隣接辺を走査してカレントディレクトリの `graph.dot` に書き、`dot` でPDFを作って `evince` を起動します。DOTの生成は頂点数・辺数に比例し、描画コストは外部ツール次第です。出力名は空白を含まない固定名を使います。例のDOT生成は外部コマンドをスタブ化して確認しました。操作できるブラウザ表示には [グラフのブラウザ表示](visualizer.html) を選べます。
