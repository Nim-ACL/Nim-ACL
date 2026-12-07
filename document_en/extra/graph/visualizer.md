# Graph visualization in a browser

Render vertices, edges and weights as a graph in a browser.

## Minimal example

```nim
import atcoder/extra/graph/[graph_template, visualizer]

proc showGraph() =
  var g = initGraph(2)
  g.addEdge(0, 1, 3)
  visualize(g, @["start", "goal"])
showGraph()
```

## Contract and alternatives

`visualize(g, labels, base)` writes `graph.html` and opens the default browser. Supply one label per vertex. Labels enter JavaScript string literals, so use simple fixed labels. Undirected edges with the same endpoints are combined. Generating the HTML takes time proportional to the graph and label text, and displaying it requires vis-network. The example’s HTML generation was checked with the browser launcher stubbed. Use [Graphviz](graphviz.html) for PDF output.
