# Chromatic numbers of small graphs

Investigate the number of vertex colors using independent-set subset DP and modular tests. This is vertex coloring, not edge coloring, and it does not reconstruct a color for each vertex.

## Minimal example

```nim
import atcoder/extra/graph/chromatic_number
let triangle = @[@[false,true,true], @[true,false,true], @[true,true,false]]
doAssert chromatic_number(triangle) == 3
let path = @[@[false,true,false], @[true,false,true], @[false,true,false]]
doAssert chromatic_number(path) == 2
doAssert chromatic_number(newSeq[seq[bool]]()) == 0
```

## API and input

`chromatic_number(g: seq[seq[bool]]): int` returns a color count. Supply a symmetric N×N adjacency matrix with a false diagonal. Weights and edge multiplicities are not inputs. The empty graph returns zero. The input is unchanged.

The algorithm counts independent subsets and tests one color, two colors, and so on. It uses three **fixed moduli**, 10^9+7, 10^9+11 and 10^9+21; there is no random-seed parameter.

## Modular tests and integer bounds

The API does not provide a general proof excluding a nonzero count that is zero under all three moduli. When integer arithmetic remains valid, detecting a nonzero residue establishes colorability with the tested color count; collisions with zero can overestimate the minimum. A small exhaustive-test PASS is not a proof of exactness for every input.

The subset-array length 2^N, independent-set counts, modular products and accumulated test sums must fit int. N<=20 on a 64-bit-int target is a practical guideline; integer width alone does not make larger graphs feasible. This is not a 32-bit or arbitrary-size graph certificate.

## Complexity and alternatives

Counting the three moduli as a constant, time is O(N·2^N), and auxiliary space O(2^N), excluding input. At N=20 the two int arrays alone use about 16 MiB. Only the count is returned, without a color-assignment sequence.

[Randomized independent-set search](maximum_independent_set.html) is a different heuristic and cannot replace the exact independent-subset counts in this DP. An ordinary two-color traversal is simpler when only bipartiteness is needed.

## Verification and related problem

All 1,100 simple undirected graphs with zero through five vertices are compared with an independent backtracking color-assignment oracle. The examples and oracle target Nim 1.6.20/2.2.4/2.2.10, C++/refc/checked.

[Library Checker Chromatic Number](https://judge.yosupo.jp/problem/chromatic_number) asks for the exact number. An existing module, a small local oracle, an official-format runner and online acceptance are separate qualification states.
