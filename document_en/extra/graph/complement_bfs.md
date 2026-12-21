# Complement graph BFS

`complementBfsDistances(graph, source)` accepts an adjacency list indexed from zero. It returns the minimum number of edges from the source when each directed edge between distinct vertices exists exactly when the supplied list does not contain it. For an undirected graph, include each supplied edge in both lists. Unreachable vertices have distance −1. Vertex IDs and the source must be valid. Duplicate entries and self-loops do not affect the result.

The algorithm keeps an array of unvisited vertices. After marking the listed outgoing neighbors of a dequeued vertex, it visits the unmarked entries and retains the marked entries. Every retained entry can be charged to a supplied edge, and each removed entry is charged once to its vertex. Time is O(V + E) and auxiliary space is O(V), where E counts the supplied adjacency entries.

```nim
import atcoder/extra/graph/complement_bfs

let excluded = @[@[1], @[0], newSeq[int]()]
doAssert complementBfsDistances(excluded, 0) == @[0, 2, 1]
```
