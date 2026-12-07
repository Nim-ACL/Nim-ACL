# Maximum general graph matching (Gabow–Edmonds)

Find as many vertex-disjoint edges as possible in an undirected graph, including graphs with odd cycles.

## Minimal example

```nim
import atcoder/extra/graph/gabow_edmonds

var g = initGabowEdmonds(5)
for (u, v) in [(0, 1), (1, 2), (2, 0), (2, 3), (3, 4)]:
  g.add_edge(u, v)
doAssert g.maxMatching().len == 2
```

## API and tradeoffs

Create the graph with `initGabowEdmonds(n)` and add edges between distinct vertices in `0 ..< n` with `add_edge(u, v)`. Call `maxMatching()` once after construction. It returns a sequence of vertex pairs. The order and the choice among multiple optimum matchings are unspecified. Construct a fresh graph to solve again after changing its edges.

The adjacency and search state take O(V+E) space. Time is spent on augmenting-path searches and label updates around odd cycles. For a bipartite graph, [Hopcroft–Karp](hopcroft_karp.html) accepts explicit left and right parts and can recover a minimum vertex cover.

[Library Checker: General Matching](https://judge.yosupo.jp/problem/general_matching)
