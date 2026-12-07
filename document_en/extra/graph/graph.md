# Curated graph facade

`atcoder/extra/graph/graph` is a curated convenience facade for commonly used graph algorithms.
It re-exports a deliberately bounded set of existing modules; it does not reimplement algorithms or add wrapper APIs.

```nim
import atcoder/extra/graph/graph
```

## Compatibility policy

- Existing direct imports remain supported.
- Direct module imports remain the advanced-user path when precise control or an unselected algorithm is needed.
- Existing modules are not renamed, moved, deleted or deprecated by this facade.
- The facade is curated rather than export-all.

## Included modules

| Category | Module | Direct import |
| --- | --- | --- |
| Graph representation | `graph_template` | `import atcoder/extra/graph/graph_template` |
| Shortest paths | `dijkstra` | `import atcoder/extra/graph/dijkstra` |
| Shortest paths | `bellman_ford` | `import atcoder/extra/graph/bellman_ford` |
| All-pairs shortest paths | `warshall_floyd` | `import atcoder/extra/graph/warshall_floyd` |
| DAG utilities | `topological_sort` | `import atcoder/extra/graph/topological_sort` |
| Connectivity | `lowlink` | `import atcoder/extra/graph/lowlink` |
| Cycle detection | `cycle_detection` | `import atcoder/extra/graph/cycle_detection` |
| Minimum spanning trees | `kruskal` | `import atcoder/extra/graph/kruskal` |
| Minimum spanning trees | `prim` | `import atcoder/extra/graph/prim` |
| Functional graphs | `functional_graph` | `import atcoder/extra/graph/functional_graph` |
| Offline connectivity | `offline_dynamic_connectivity` | `import atcoder/extra/graph/offline_dynamic_connectivity` |

## Name collisions

Several generic exported names occur in more than one selected module: ``<``, ``[]``, `dst`, `id`, `len`, `path`, `src`, `weight`.
The complete facade and representative symbols were compiled on Nim 2.2.10 and 2.2.4 with the C and C++ backends.
When an unqualified generic name is ambiguous, use the corresponding direct module import.

## Deferred scope

- `STATIC_GRAPH_ALTERNATIVE_REPRESENTATION`
- `DIJKSTRA_RADIX_HEAP`
- `MULTI_DIMENSIONAL_DIJKSTRA`
- `FLOW_AND_MIN_COST_FLOW`
- `MATCHING_AND_ASSIGNMENT`
- `ADVANCED_UNDIRECTED_DECOMPOSITION`
- `EULER_TOUR_AND_TREE_ALGORITHMS`
- `REROOTING`
- `GRAPH_VISUALIZATION`
- `CHROMATIC_NUMBER`
- `MAXIMUM_INDEPENDENT_SET`
- `BIPARTITE_EDGE_COLORING`
- `MINIMUM_ARBORESCENCE`
- `RAW_ADD_REMOVE_ODC_EVENT_BUILDER`
- `GLOBAL_ALL_LIBRARY_FACADE`

## Graph / CSR / shortest-path selection

GraphTemplate supports incremental directed `addEdge` and undirected `addBiEdge`. `rev` is a local adjacency index, and a self-loop is stored once. StaticGraph is an undirected CSR builder: add all edges, call `build()` once, then traverse without further mutation. It stores two arcs per edge, even a self-loop; `rev` indexes the global `g.elist` array. The returned insertion id is a builder id, not a post-build CSR position. The representations remain separate.

`dijkstra`, `dijkstra01` and `dijkstra_radix_heap` return results combining distances and predecessor metadata. Check that a distance is finite before calling `path(v)`. On v0.5.3, stored slots do not indicate reachability. Multiple sources (including an empty sequence) are supported; one shortest path from any source is returned, and equal-length ties are unspecified. Distances use `T.inf` as the unreachable sentinel: all finite distances must be below it and evaluated sums must fit the type. Ordinary Dijkstra requires nonnegative weights, 0-1 BFS requires only 0/1, and radix Dijkstra requires nonnegative integers. Unit-weight BFS can use the existing `dijkstra01`; no alias is needed.

Bellman-Ford permits negative edges and marks vertices affected by reachable negative cycles as `-T.inf`. Its path helper, and Floyd-Warshall path reconstruction, require an existing finite shortest path; do not reconstruct through a negative cycle. Prim returns a tree of the start component, whereas Kruskal returns a minimum spanning forest. They are not interchangeable on disconnected input. LCA, HLD and Euler Tour require a connected tree and a valid root (nonempty input). LCA distance counts edges, not weights. LCA/HLD preprocessing is recursive and process-stack limits still apply.

The facade export list is unchanged. StaticGraph, radix Dijkstra, LCA and HLD still use direct imports. The old alternate directed/undirected Graph type is not a drop-in replacement for GraphTemplate. Table-backed construction may require caller `std/tables`; 0-1 BFS with that representation is not qualified here. Use direct modules when import cost matters.
