# SCC

It calculates the strongly connected components of directed graphs.

## Minimal Nim example

```nim
import atcoder/scc
var graph = initSccGraph(3)
graph.add_edge(0, 1)
graph.add_edge(1, 0)
graph.add_edge(1, 2)
let components = graph.scc()
doAssert components.len == 2
doAssert components[0].len == 2
doAssert 0 in components[0] and 1 in components[0]
doAssert components[1] == @[2]
```

## Constructor

```nim
var graph = initSccGraph(n)
```

It creates a directed graph with $n$ vertices and $0$ edges.

**@{keyword.constraints}**

- $0 \leq n \leq 10^8$

**@{keyword.complexity}**

- $O(n)$

## add_edge

```nim
graph.add_edge(src, dst)
```

It adds a directed edge from the vertex `from` to the vertex `to`.

**@{keyword.constraints}**

- $0 \leq \mathrm{from} \lt n$
- $0 \leq \mathrm{to} \lt n$

**@{keyword.complexity}**

- $O(1)$ amortized

## scc

```nim
graph.scc(): seq[seq[int]]
```

It returns the list of the "list of the vertices" that satisfies the following.

- Each vertex is in exactly one "list of the vertices".
- Each "list of the vertices" corresponds to the vertex set of a strongly connected component. The order of the vertices in the list is undefined.
- The list of "list of the vertices" are sorted in topological order, i.e., for two vertices $u, v$ in different strongly connected components, if there is a directed path from $u$ to $v$, the list contains $u$ appears earlier than the list contains $v$.

**@{keyword.complexity}**

- $O(n + m)$, where $m$ is the number of added edges.

## @{keyword.examples}

@{example.scc_practice}

## Nim usage notes

Use a mutable graph for edge insertion. The scc result is a sequence of components. A size limit does not guarantee sufficient memory. Existing snake_case spellings and normal Nim UFCS are retained; no new naming aliases are introduced.
