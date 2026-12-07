# Rerooting tree DP

Compute a tree-DP answer for every possible root. This example finds each vertex's maximum unweighted distance to another vertex.

## Minimal example

```nim
import atcoder/extra/tree/rerooting
proc extend(a: int, child: int): int = a + 1
proc merge(a, b: int): int = max(a, b)
var dp = initReRooting[int](4, extend, merge, 0)
dp.add_edge(0, 1)
dp.add_edge(1, 2)
dp.add_edge(2, 3)
dp.solve()
doAssert dp[0] == 3 and dp[1] == 2
doAssert dp[2] == 2 and dp[3] == 3

```

## API

`initReRooting[T,Weight](N,f,merge,mi,g)` uses `f(a,child,weight):T` to transform a neighbor's contribution, merge to combine contributions, mi as its identity, and `g(merged,vertex):T` to process the current vertex. Overloads omit the weight argument or omit g. An omitted g is the identity `g(a,v)=a`, not the vertex number.

Add unweighted edges with `add_edge(u,v)`, weighted edges with `add_bi_edge(u,v,w)`, or direction-dependent weights with `add_bi_edge(u,v,w1,w2)`. Weighted insertion is not an `addEdge` overload. Call `solve(root=0)` before reading `dp[v]`.

## Contracts and cost

Use a nonempty connected undirected tree with vertices 0..N-1, without loops, parallel edges or cycles. Merge needs an identity and associativity. **The current suffix fold reverses order, so use a commutative merge.** This is not a general noncommutative-monoid implementation. Callbacks must not destructively modify operands; intermediates must fit.

For O(1) callbacks, solve costs O(N) time and space; reading `dp[v]` costs O(deg(v)). DFS is recursive, so deep trees can exhaust the stack. Run solve again after changing edges. The [existing tree-DP explanation](https://algo-logic.info/tree-dp/) is retained. For a single longest path use tree diameter; for dynamic path folds consider HLD.

## Existing verification example

@{example.rerooting_practice}
