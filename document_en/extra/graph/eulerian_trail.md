# Euler trails and circuits

Use each edge once and return the traversal as edge IDs. This module has its own mutable builder rather than accepting a Graph facade value.

## Minimal example

```nim
import atcoder/extra/graph/eulerian_trail
var paths = initEulerianTrail(4, true) # directed, vertices 0..<4
paths.add_edge(0, 1)                  # edge ID 0
paths.add_edge(1, 2)                  # edge ID 1
let trails = paths.enumerate_semi_eulerian_trail()
doAssert trails == @[@[0,1]]
doAssert paths.get_edge(trails[0][0]) == (0,1)
```

## Recommended API and output

In `initEulerianTrail(V,directed)`, directed is a static bool: true for directed edges, false for undirected edges. Calls to `add_edge(a,b)` assign consecutive IDs starting at zero. `get_edge(id)` returns the endpoints as inserted. Self-loops and parallel edges are allowed; endpoints must be in 0..<V.

`enumerate_eulerian_trail()` is for **circuits**: it checks equal directed in/out degrees or even undirected degrees. `enumerate_semi_eulerian_trail()` also permits different start/end vertices and can return circuits.

The output `seq[seq[int]]` contains one edge-ID sequence per component containing edges. A disconnected graph can yield several sequences; isolated vertices are omitted. An empty output can mean either no edges or failure to meet the degree conditions, so it is not a success flag. Check the number of nonempty components when one trail through the entire graph is required.

For undirected edges the output does not directly encode the traversal direction. Reconstruct it from the previous vertex and the endpoints returned by get_edge. Do not rely on a particular circuit start or tie order.

## Destructive traversal and complexity

Enumeration pops internal adjacency lists and changes visited state. Use **one enumeration per builder**. Rebuild from the original edge list before another enumeration or subsequent additions. Ordinary value copying is not a persistent-snapshot/deep-clone API.

Construction/storage take O(V+E); an edge addition is amortized O(1). Circuit enumeration takes O(V+E) time. The semi version also finds components through DSU, taking O(V+E α(V)) time. Both use O(V+E) space including output. Traversal uses an explicit stack. Degree counts and edge counts must fit int.

## Alternatives and verification

Use [cycle_detection](cycle_detection.html) when only one cycle is needed. Visiting every vertex once is a different problem. Existing `tests/test_extra_graph_eulerian_trail.nim` checks directed/undirected circuits, a semi trail and edge-ID reconstruction. The path, circuit and empty-builder examples here are checked on Nim 1.6.20/2.2.4/2.2.10.
