# Shortest paths over multidimensional states

Explore tuple-valued states using transitions with nonnegative weights.

## Limitation reproducer

> **Known library failure** The v0.5.3 check failed with Nim 1.6.20, 2.2.4, 2.2.10. If coordinates can be mapped to vertex IDs and edge weights are nonnegative, use [Dijkstra](dijkstra.html).

```nim
import atcoder/extra/graph/dijkstra_multi_dimensional
import std/[sequtils, sets, tables]

type Grid = object
  dim: (int, int)
template Weight(_: typedesc[Grid] or Grid): typedesc = int
template P(_: typedesc[Grid] or Grid): typedesc = (int, int)


iterator adj(g: Grid; distance: int; p: Grid.P): (int, Grid.P) =
  if p[0]+1 < g.dim[0]: yield (distance+2, (p[0]+1, p[1]))
  if p[1]+1 < g.dim[1]: yield (distance+1, (p[0], p[1]+1))
let dist = dijkstra(Grid(dim: (2, 3)), (0, 0), 100)
doAssert dist[1][2] == 4
```

## Contract and alternatives

`adj(g,d,p)` takes the current absolute distance d and state p, and yields the next absolute distance and state. The implementation selects tuple-indexed arrays when the graph provides `dim`, otherwise tables. Cost depends on generated transitions and binary heap insertions. The current standalone example passed with Nim 1.6.20, 2.2.4, and 2.2.10. Import order was checked with ordinary Dijkstra on Nim 2.2.4 and 2.2.10. The existing Nim 1.6.20 internal FieldDefect in ordinary Dijkstra can still prevent calling both variants. See [Dijkstra](dijkstra.html) for a conventional graph.

The related reference below may have different prerequisites or a different API. [Dijkstra](dijkstra.html)

## TupleSeq

Construct a nested sequence with `TupleSeq(dimensions, initial)`. Supply a tuple of nonnegative lengths. Tuple literals and tuple-valued variables are supported. The first tuple element gives the outer length. The initializer runs for each cell that is constructed.

```nim
import atcoder/extra/graph/dijkstra_multi_dimensional

let dimensions = (rows: 2, columns: 3)
let table = TupleSeq(dimensions, 7)
doAssert table == @[@[7, 7, 7], @[7, 7, 7]]
```
