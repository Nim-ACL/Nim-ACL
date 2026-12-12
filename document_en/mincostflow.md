# MinCostFlow

It solves [Minimum-cost flow problem](https://en.wikipedia.org/wiki/Minimum-cost_flow_problem).

## Minimal Nim example

```nim
import atcoder/mincostflow
var graph = initMCFGraph[int, int](3)
let first = graph.add_edge(0, 1, 2, 1)
discard graph.add_edge(1, 2, 2, 2)
let (amount, cost) = graph.flow(0, 2, 2)
doAssert (amount,cost) == (2,6)
doAssert graph.get_edge(first).flow == 2
```

### Largest representable distance

A reachable shortest distance can be `high(Cost)`. The example uses nonnegative original costs and sends one unit to keep the total cost representable. Residual reverse edges can carry negative costs. Reduced costs, potentials, products and cumulative costs must fit the chosen `Cost`. Call `reset()` before solving the same graph again.

```nim
import atcoder/mincostflow
var graph = initMCFGraph[int, int](3)
discard graph.add_edge(0, 1, 1, high(int) - 1)
discard graph.add_edge(1, 2, 1, 1)
doAssert graph.slope(0, 2, 1) == @[(0, 0), (1, high(int))]
graph.reset()
doAssert graph.flow(0, 2, 1) == (1, high(int))
```

## Constructor

```nim
var graph = initMCFGraph[Cap, Cost](n)
```

It creates a directed graph with $n$ vertices and $0$ edges. `Cap` and `Cost` are the type of the capacity and the cost, respectively.

**@{keyword.constraints}**

- $0 \leq n \leq 10^8$
- Use integer Cap and signed integer Cost, such as Nim int/int64; `ll` is not a Nim built-in alias.

**@{keyword.complexity}**

- O(1) for this constructor: it stores n and starts an empty edge sequence. Residual graph construction during flow/slope uses O(n+m).

## add_edge

```nim
graph.add_edge(src, dst, cap, cost): int
```

It adds an edge oriented from `from` to `to` with capacity `cap` and cost `cost`. It returns an integer $k$ such that this is the $k$-th edge that is added.

**@{keyword.constraints}**

- $0 \leq \mathrm{from}, \mathrm{to} \lt n$
- $0 \leq \mathrm{cap}, \mathrm{cost}$

**@{keyword.complexity}**

- $O(1)$ amortized

## flow

```nim
graph.flow(s, t): tuple[cap: Cap, cost: Cost]
graph.flow(s, t, flow_limit): tuple[cap: Cap, cost: Cost]
```

- It augments the flow from $s$ to $t$ as much as possible. It returns the amount of the flow and the cost.
- (1) It augments the $s-t$ flow as much as possible.
- (2) It augments the $s-t$ flow as much as possible, until reaching the amount of `flow_limit`.

**@{keyword.constraints}**

- same as `slope`.

**@{keyword.complexity}**

- same as `slope`.

## slope

```nim
graph.slope(s, t): seq[tuple[cap: Cap, cost: Cost]]
graph.slope(s, t, flow_limit): seq[tuple[cap: Cap, cost: Cost]]
```

Let $g$ be a function such that $g(x)$ is the cost of the minimum cost $s-t$ flow when the amount of the flow is exactly $x$. $g$ is known to be piecewise linear.
It returns $g$ as the list of the changepoints, that satisfies the followings.

- The first element of the list is $(0, 0)$.
- The named `cap` coordinate strictly increases. The `cost` coordinate is nondecreasing; it can stay equal along a zero-cost segment.
- No three changepoints are on the same line.
- (1) The last element of the list is $(x, g(x))$, where $x$ is the maximum amount of the $s-t$ flow.
- (2) The last element of the list is $(y, g(y))$, where $y = \min(x, \mathrm{flow\_limit})$.

**@{keyword.constraints}**

Let $x$ be the maximum cost among all edges.

- $s \neq t$
- Do not repeat `slope` / `flow` while carrying a previous flow; call `reset()` before a fresh solve.
- The total amount of the flow is in `Cap`.
- The total cost of the flow is in `Cost`.
- (Cost : `int`): $0 \leq nx \leq 2 \times 10^9 + 1000$
- (Cost : `ll`): $0 \leq nx \leq 8 \times 10^{18} + 1000$

**@{keyword.complexity}**

- $O(F (n + m) \log n)$, where $F$ is the amount of the flow and $m$ is the number of added edges.

## edges

```nim
MCFEdge[Cap, Cost]  # exported src, dst; cap, flow; cost
graph.get_edge(i): MCFEdge[Cap, Cost]
graph.edges(): seq[MCFEdge[Cap, Cost]]
```

- It returns the current internal state of the edges.
- The edges are ordered in the same order as added by `add_edge`.

**@{keyword.constraints}**

- (1): $0 \leq i \lt m$

**@{keyword.complexity}**

- (1): $O(1)$
- (2): $O(m)$, where $m$ is the number of added edges.

## Updating capacity and cost

v0.5.3 has a known limitation when changing an existing edge. Rebuild the graph to change those values.

## @{keyword.examples}

@{example.mincostflow_practice}

## Integer and storage requirements

Require nonnegative original edge costs and capacities, valid vertices, distinct source/sink, a nonnegative limit, and intermediate reduced costs, potentials and products representable in Cost. Cost must be signed because the residual graph has negative reverse costs. The C++ int/ll bounds quoted above are upstream sufficient conditions, not a promise for arbitrary Nim generic types. `flow` / `slope` build O(n+m) residual storage; the constructor itself does not allocate an n-element adjacency list. Integer capacity is needed for the flow-dependent complexity bound.

Use `get_edge` for a single record and `edges()` on a mutable graph for the insertion-ordered sequence. A returned record is not an update handle. See [MaxFlow](./maxflow.html) when costs are irrelevant and [shortest paths](./guide/shortest_paths.html) when there is no capacity coupling.
