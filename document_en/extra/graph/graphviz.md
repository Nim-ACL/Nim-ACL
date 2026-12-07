# Graph rendering with Graphviz

Write a debug graph to DOT and render it as a PDF.

## Minimal example

```nim
import atcoder/extra/graph/[graph_template, graphviz]

const DEBUG = true
proc saveGraph() =
  var g = initGraph(2)
  g.addEdge(0, 1, 3)
  graphviz(g, "graph.pdf")
saveGraph()
```

## Contract and alternatives

With DEBUG set to true, `graphviz(g,fname,base)` scans vertices and adjacency edges, writes `graph.dot` in the working directory, runs `dot` to make a PDF and invokes `evince`. DOT generation is linear in graph size. Rendering is delegated to Graphviz. Use a fixed filename without spaces. The example’s DOT generation was checked with external commands stubbed. See [browser graph visualization](visualizer.html) for an interactive view.
