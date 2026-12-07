# Shorter code with existing APIs

> Use Nim 2.2 for the shortest-path example.

> For v0.5.3, use the distance to test reachability. Call `path` only on reached vertices.

These examples target the released v0.5.3.
See [development status](development_status.html) and [version scope](version_compatibility.html).
They reuse existing APIs rather than introducing aliases.

## Apply a matrix power to a vector

This deterministic kernel follows the repeated-transition pattern in ABC199 F.
The original contest solution was read without modification.

```nim
import atcoder/modint
import atcoder/extra/math/matrix
type Mint = modint1000000007
type MT = DynamicMatrixType(Mint)
var a = MT.init(2, 2)
for i in 0 ..< 2:
  for j in 0 ..< 2: a[i, j] = Mint(2).inv
let v = MT.initVector([1, 3])
doAssert (a ^ 5) * v == MT.initVector([2, 2])
```

Use `(a ^ k) * v` for this release. See [Matrix](../extra/math/matrix.html) for dimensions and algebraic requirements.

## Reuse a shortest-path result

```nim
import atcoder/extra/graph/[graph_template, dijkstra]
var g = initGraph(4)
g.addEdge(0, 1, 2)
g.addEdge(1, 2, 3)
g.addEdge(0, 2, 9)
var shortest = g.dijkstra(0)
doAssert shortest[2] == 5
doAssert shortest.path(2) == @[0, 1, 2]
```

The ABC191 E solution motivated the distance-use example. When a path is also
needed, `path(v)` replaces a manual predecessor walk and reversal without running
the search again. Check the distance against `T.inf` for reachability. Historical tuple-based
`g.dijkstra(s)[0]` now denotes the distance to vertex zero, so check the original
version before migrating it. Dijkstra requires nonnegative weights; see the
[shortest-path guide](shortest_paths.html) for alternatives.

## Request the required FPS precision

```nim
import atcoder/extra/math/fps
type Mint = modint998244353
let f = initFormalPowerSeries[Mint](@[1, -1, -1])
let coefficients = f.inv(8)
doAssert coefficients.len == 8
```

`inv(8)` requests coefficients zero through seven directly. The expression
`(F(1) / F([1,-1,-1])).pre(8)` is also possible after
`useFPS(Mint{x}, F, prec = 8)`, but `prec` is the constructor's default length,
not a precision limit applied to every operation. Slicing a completed result
and avoiding unnecessary work inside an operation are different.
For an ABC179 D style interval-transition problem, keep the simple DP when it
already meets the requirements. See [FPS](../extra/math/formal_power_series.html)
for coefficient-field and constant-term requirements.

## Keep Nim's existing range and initialization conventions

| Operation | Existing API |
|---|---|
| Fenwick point addition / range sum | `bit.add(i, x)` / `bit.sum(l ..< r)` |
| Segment Tree assignment / product | `seg.set(i, x)` or `seg[i] = x` / `seg.prod(l ..< r)` |
| Lazy Segment Tree range action | `seg.apply(l ..< r, f)` |
| Construction after choosing a type | `Type.init(...)` or the existing `initXxx(...)` factory |

`l ..< r` denotes a half-open range; `l .. r` includes both endpoints. Existing
Slice, operator and UFCS extensions remain available. Structures with different
algebraic requirements need not share one implementation. Consult individual
references for ownership, copies and snapshot semantics.
