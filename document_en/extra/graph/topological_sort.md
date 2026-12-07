# Topological Sort

## What it does

Repeatedly remove zero-indegree vertices from a directed graph. A DAG yields
an ordering of every vertex.

## Minimal example

```nim
import atcoder/extra/graph/[graph_template, topological_sort]
var g = initGraph(3)
g.addEdge(0,1)
g.addEdge(1,0)
let order = g.topologicalSort()
doAssert order == @[2] # a partial prefix, not an empty failure marker
let isDag = order.len == g.len
doAssert not isDag
```

## Recommended API

Use `g.topologicalSort(): seq[int]`. The graph is a DAG exactly when the result
length equals g.len. A cyclic graph can return a nonempty processed prefix;
empty-result testing alone is incorrect. An empty graph has an empty valid
DAG ordering.

## Contracts and complexity

Vertices are0..<g.len. Time/storage are O(V+E), without recursive DFS.
Parallel edges each contribute indegree; a self-loop is a cycle. Disconnected
DAGs work. A stack manages zero-indegree vertices, so the result is not
promised to be lexicographically minimal. Weights are ignored and the graph
is unchanged. Recompute after changing edges.

## Applications and verification

Use it for dependency-ordered DP or scheduling. Use [SCC](../../scc.html) to
analyze cyclic components. `tests/documentation/graph_selection.nim` verifies
DAG edge order and a cyclic graph's nonempty prefix.
