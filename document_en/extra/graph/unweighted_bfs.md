# Unweighted breadth-first distances

~~~nim
import atcoder/extra/graph/[graph_template, unweighted_bfs]

var graph = initGraph(4)
graph.addBiEdge(0, 1)
graph.addBiEdge(1, 2)
doAssert bfsDistances(graph, 0) == @[0, 1, 2, -1]
~~~

| API | Inputs and result |
| --- | --- |
| GraphLike | vertexCount yields the number of densely numbered, zero-based vertices. |
| UnweightedGraphLike | Also provides neighbors(g,u) which yields destination IDs as int. |
| bfsDistances(graph, source) | Source and all neighbor IDs must lie in 0..<vertexCount. Returns a new sequence with distances in edges, or −1 for vertices unreachable from source. |

Built-in adapters read Graph, seq[seq[int]], and a built StaticGraph. A borrowed CSR or matrix view can supply the same two operations. Keep the original storage alive and unchanged during traversal. The algorithm makes no converted graph or adjacency copy. It stores O(V) distances and queued vertices. Lists and CSR take O(V+E). A matrix visits one row of V cells for each reachable vertex R, taking O(V+RV).

The same vertex and adjacency operations can support DFS. Euler Tour additionally needs rooted-tree rules and ordering. Dijkstra requires weighted edges and its own weight contract. Existing GraphC names and algorithms are retained.
