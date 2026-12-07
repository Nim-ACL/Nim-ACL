# MaxFlow

It solves [maximum flow problem](https://en.wikipedia.org/wiki/Maximum_flow_problem).

## Minimal Nim example

```nim
import atcoder/maxflow
var graph = init_mf_graph[int](4)
let first = graph.add_edge(0, 1, 3)
graph.add_edge(0, 2, 2)
graph.add_edge(1, 3, 2)
graph.add_edge(2, 3, 4)
graph.add_edge(1, 2, 1)
doAssert graph.flow(0, 3, 2) == 2
doAssert graph.flow(0, 3) == 3  # additional flow
let edge = graph.get_edge(first)
doAssert edge.src == 0 and edge.dst == 1
doAssert edge.cap == 3 and edge.flow == 3
doAssert graph.edges().len == 5
doAssert graph.min_cut(0) == @[true, false, false, false]
```

## Constructor

```nim
var graph = init_mf_graph[Cap](n)
```

It creates a graph of `n` vertices and $0$ edges. `Cap` is the type of the capacity.

**@{keyword.constraints}**

- $0 \leq n \leq 10^8$
- Use a machine integer capacity type such as Nim `int` or `int64`; there is no built-in `ll` alias

**@{keyword.complexity}**

- $O(n)$

## add_edge

```nim
graph.add_edge(src, dst, cap): int
```

It adds an edge oriented from the vertex `from` to the vertex `to` with the capacity `cap` and the flow amount $0$. It returns an integer $k$ such that this is the $k$-th edge that is added.

**@{keyword.constraints}**

- $0 \leq \mathrm{from}, \mathrm{to} \lt n$
- $0 \leq \mathrm{cap}$

**@{keyword.complexity}**

- $O(1)$ amortized

## flow

```nim
graph.flow(s, t): Cap
graph.flow(s, t, flow_limit): Cap
```

- It augments the flow from $s$ to $t$ as much as possible. It returns the amount of the flow augmented.
- You may call it multiple times. See [Appendix](./appendix.html) for further details.

**@{keyword.constraints}**

- $s \neq t$
- The answer should be in `Cap`.

**@{keyword.complexity}**

- $O(\min(n^{\frac{2}{3}}m, m^{\frac{3}{2}}))$ (if all the capacities are $1$) or
- $O(n^2 m)$ (general),

where $m$ is the number of added edges.

## min_cut

```nim
graph.min_cut(s): seq[bool]
```

It returns a vector of length $n$, such that the $i$-th element is `true` if and only if there is a directed path from $s$ to $i$ in the residual network.
The returned vector corresponds to a $s-t$ minimum cut after calling `flow(s, t)` exactly once without `flow_limit`. See [Appendix](./appendix.html) for further details.

**@{keyword.complexity}**

- $O(n + m)$, where $m$ is the number of added edges.

## get_edge / edges

```nim
MFEdge[Cap]  # exported src, dst: int; cap, flow: Cap
graph.get_edge(i): MFEdge[Cap]
graph.edges(): seq[MFEdge[Cap]]
```

- It returns the current internal state of the edges.
- The edges are ordered in the same order as added by `add_edge`.

**@{keyword.constraints}**

**@{keyword.complexity}**

- (1): $O(1)$
- (2): $O(m)$, where $m$ is the number of added edges.

## change_edge

```nim
graph.change_edge(i, new_cap, new_flow)
```

It changes the capacity and the flow amount of the $i$-th edge to `new_cap` and `new_flow`, respectively. It doesn't change the capacity or the flow amount of other edges. See [Appendix](./appendix.html) for further details.

**@{keyword.constraints}**

- $0 \leq \mathrm{newflow} \leq \mathrm{newcap}$

**@{keyword.complexity}**

- $O(1)$

## @{keyword.examples}

@{example.maxflow_practice}

## Nim contracts and related tools

The fenced call signatures describe APIs; the minimal example is a complete program. `initMaxFlow[Cap](n)` is an existing constructor too. Edge IDs are zero-based and remain in insertion order, including loops and parallel edges. `flow` mutates residual capacities and returns **additional** flow; calling it repeatedly for the same source/sink is supported. Require valid vertices, distinct source/sink, nonnegative capacities/limit, and all intermediate capacities and total flow to fit Cap. The constructor allocates O(n) space; persistent storage is O(n+m), and flow has O(n) work arrays and a recursive DFS that can be O(n) deep.

`change_edge` checks `0 <= new_flow <= new_cap` and updates one forward/reverse pair; it does not restore conservation at other vertices. Preserve a feasible flow before solving again. `min_cut` always reports residual reachability; it certifies a minimum cut only after maximum flow is exhausted for the same source/sink. Use the costed solver below when edges have a cost, or [DSU](./dsu.html) for undirected connectivity alone.
