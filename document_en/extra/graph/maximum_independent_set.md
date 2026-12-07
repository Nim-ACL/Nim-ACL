# Randomized independent-set search

Find a large vertex set containing no adjacent pair. The public name is `maximum_independent_set`, but the implementation is a **repeated randomized greedy heuristic, without an optimality guarantee**.

## Minimal example

```nim
import std/random
import atcoder/extra/graph/maximum_independent_set
randomize(2718)
let path = @[@[0,1,0,0], @[1,0,1,0], @[0,1,0,1], @[0,0,1,0]]
let chosen = maximum_independent_set(path, trial=64)
doAssert chosen.len == 2
for i in 0..<chosen.len:
  for j in 0..<i: doAssert path[chosen[i]][chosen[j]] == 0
```

This path yields size two, but general graphs have no corresponding optimum guarantee. On a star with three leaves, one trial can select only the center, returning size one although the optimum is three.

## API and input

`maximum_independent_set(g,trial=1_000_000)` returns a sequence of zero-based vertex IDs in ascending order. Use a symmetric N×N adjacency matrix with N<=64. The examples use int entries: zero for no edge and nonzero for an edge. The implementation ignores diagonal entries; supply a zero diagonal for a simple undirected graph. Edge weights are not optimized.

trial is a nonnegative trial budget. Zero trials return an empty set. Each positive trial shuffles the vertex order, adds feasible vertices greedily, and keeps the largest result seen. The input is unchanged. This does not return all trials or a uniformly sampled independent set.

## Randomness and complexity

The routine consumes std/random's shared random state. For reproducible experiments, fix the seed and other random consumption before the call. Concrete shuffle orders and tie results are not promised to match between compiler/library versions.

Preprocessing takes O(N²), search O(trial·N), and auxiliary space O(N), excluding input. Adjacency checks use a 64-bit set representation. The default million trials can be substantial even in a short ABC solution; choose the required search budget explicitly.

## Alternatives and verification

Do not use the function name as evidence that it meets an exact maximum-independent-set judge contract. For bipartite graphs, complementing a minimum vertex cover from [Hopcroft–Karp](hopcroft_karp.html) gives an exact maximum independent set. General exact optimization needs another method.

The path example and a bounded search through at most 128 seeds for the star counterexample are run on three versions. The heuristic limitation is not relabeled as an implementation bug or an exact-algorithm PASS.
