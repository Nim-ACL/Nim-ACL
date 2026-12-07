# Bitwise elimination over GF(2)

Treat bit strings as row vectors over GF(2) and eliminate with xor. This is separate from ordinary integer/Modint Gaussian elimination using field division.

`base(a,n)` processes bits 0..<n in increasing order and returns `(base,pivot,rest)`. Bit pivot[i] is one in base[i] and zero in every other basis row. Rest contains the remaining rows whose processed bits are all zero; bits outside the requested range may remain set. Rank over the requested coordinates is base.len.

T must support bit indexing, xor and ordinary value copying. Explicitly import bitutils for integer indexing as in the example. Require 0≤n≤the available bit width, with every variable-size bitset row large enough. No deep clone of reference elements is performed.

For m rows and n requested bits, there are O(mn) bit tests/xor operations and O(m) working T values. A large bitset xor also costs its number of machine words. The result is basis information, not a full linear-system solver with consistency checking and parameterized solutions.

## Minimal example

```nim
import atcoder/extra/other/bitutils
import atcoder/extra/math/gaussian_elimination_bit
let answer = base(@[3'u64, 5'u64, 6'u64], 3)
doAssert answer.base.len == 2
doAssert answer.pivot == @[0, 1]
doAssert answer.rest == @[0'u64]
for i, row in answer.base:
  for j, p in answer.pivot:
    doAssert row[p] == (if i == j: 1 else: 0)
```
