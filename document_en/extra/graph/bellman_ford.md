# Bellman–Ford

Find shortest distances with negative edges and mark vertices affected by a negative cycle reachable from the sources.

## Minimal example

```nim
import atcoder/extra/graph/[graph_template, bellman_ford]
import atcoder/extra/other/inf
var g = initGraph(5)
g.addEdge(0, 1, 1)
g.addEdge(1, 2, -2)
g.addEdge(2, 3, 3)
let d = g.bellman_ford(0)
doAssert not d.negative_cycle
doAssert d[2] == -1 and d[3] == 2
doAssert d.path(3) == @[0, 1, 2, 3]
doAssert d[4] == int.inf

```

## Contracts

`bellman_ford(g,s)` accepts one source or a sequence of sources. `d[v]` / public `d.dist` expose distances. `d.prev` is a **sequence field**, not a `d.prev(v)` method. `d.negative_cycle` indicates a negative cycle reachable from a source, not one in an unreachable component.

Unreachable distances are `T.inf`; vertices affected by a reachable negative cycle are marked `-T.inf`. The demonstrated contract uses integer vertices and an explicit adjacency list. A generic Graph constraint does not establish that every implicit/noninteger representation supports the negative-cycle propagation branch.

Legacy `path(t)` follows predecessors. Call it **only for a reachable finite-distance target with a predecessor chain ending at a source**. It does not return an empty sequence for an unreachable target and may not terminate on a predecessor cycle. Do not substitute the safer DijkstraResult path contract.

All distance arithmetic, including intermediates with sentinels, must fit the weight type; finite magnitudes must stay below the sentinel. V full vertex/adjacency scans cost O(V(V+E)) time and O(V) result space, with an additional propagation phase after a negative cycle. The common O(VE) notation assumes enough edges. Use [Dijkstra](dijkstra.html) for nonnegative weights and [Warshall–Floyd](warshall_floyd.html) for all pairs.
