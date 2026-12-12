# Labeled tree generation with Prüfer sequences

Generate the edge list of a tree labeled from 0 through N−1. Decode a given Prüfer sequence, sample a tree, or enumerate every tree for small N.

## Minimal example

```nim
import atcoder/extra/other/random_tree

doAssert pruefer_decode(@[]) == @[(0, 1)]
doAssert pruefer_decode(@[1, 1]) == @[(0, 1), (2, 1), (1, 3)]

var count = 0
for edges in enumerate_tree(3):
  doAssert edges.len == 2
  inc count
doAssert count == 3
doAssert random_tree(6).len == 5
```

## API and requirements

| API | Inputs and results |
|---|---|
| `pruefer_decode(code)` | Decodes a length-N−2 sequence into N−1 edges. Each value must be in 0..<N. The empty sequence describes the two-vertex tree. |
| `random_tree(n)` | N≥2. Uses the default random state and samples each position in the Prüfer sequence uniformly. |
| `enumerate_tree(n)` | Use with N≥3. Iterates over Prüfer sequences to yield one tree at a time. For N=2, call `pruefer_decode(@[])` once. The current iterator repeats the same tree indefinitely at N=2. |

Decoding uses a priority queue of leaves and takes O(N log N) time and O(N) space. The same bounds apply to sampling one tree. Enumeration yields N^(N−2) trees for N≥3, so reserve it for tiny cases such as exhaustive test data. Use an empty edge list for a one-vertex tree. The module exposes decoding only.

[AtCoder Algorithm Lectures: Prüfer Code](https://info.atcoder.jp/entry/algorithm_lectures/prufer_code)

## Two vertices

For two vertices, decoding an empty Prüfer sequence with `pruefer_decode` gives the only tree, with edge `(0, 1)`.
The current `enumerate_tree(2)` yields that tree once and stops. On v0.5.3 the iterator repeatedly yields the same tree. Decode the empty sequence directly on that version.
`random_tree(2)` decodes an empty Prüfer sequence and returns one edge.
