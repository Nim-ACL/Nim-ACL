# Cycle detection and reconstruction

Find one cycle in a directed or undirected graph. The result is none when no cycle exists, including an empty graph. This does not enumerate every cycle or find a shortest cycle.

## Minimal example

```nim
import std/options
import atcoder/extra/graph/graph_template
import atcoder/extra/graph/cycle_detection
var directed = initGraph(4)
directed.addEdge(0, 1)
directed.addEdge(1, 2)
directed.addEdge(2, 0)
let cycle = directed.cycleDetection()
doAssert cycle.isSome and cycle.get.len == 3
let edges = cycle.get
for i in 0..<edges.len:
  doAssert edges[i].dst == edges[(i+1) mod edges.len].src
```

## Recommended API

`cycleDetection(g)` follows directed edges and returns `Option[seq[Edge]]`. Consecutive edges connect in cyclic order, including the last and first edges. Do not rely on a particular starting vertex, orientation or tie-breaking choice.

For an undirected graph, build edges with `addBiEdge` and call `cycleDetectionUndirected(g)`. Adding two directed edges manually does not establish the reverse-edge indices used to skip the parent edge. Parallel edges can form a two-edge cycle:

```nim
var undirected = initGraph(2)
undirected.addBiEdge(0, 1)
undirected.addBiEdge(0, 1)
doAssert undirected.cycleDetectionUndirected().get.len == 2
```

## Preconditions and complexity

These examples use an adjacency-sequence Graph with vertices 0..<g.len. Every endpoint must be in that range. Self-loops and parallel edges are supported; weights are ignored. All disconnected components are considered. Keep the graph unchanged during traversal.

Traversal takes O(V+E) time for stored adjacency lists, O(V) auxiliary arrays/recursion stack, and O(cycle length) output. Deep graphs remain subject to the process stack limit because DFS is recursive. This bound does not certify the cost of generating edges in an implicit graph.

The input is unchanged. Reference payloads inside returned edges retain ordinary Nim sharing; a deep clone is not promised.

## Alternatives and verification

Use [topological sorting](topological_sort.html) for a vertex order, or [SCC](../../scc.html) for strongly connected components. See [Graph](graph_template.html) for directed and undirected construction.

The minimal, empty-graph and parallel-edge examples are run on three compiler versions. Existing regressions are in `tests/test_extra_graph_structural.nim`. Local verification is distinct from new online judge acceptance.
