# Bitmask utilities

Use one machine integer as a set of bit positions, or enumerate its submasks.

## Minimal example

```nim
import atcoder/extra/bit/bitmask
let mask = maskFromBitIndices[uint64](0, 2, 5, 63)
doAssert bitIndices(mask) == @[0, 2, 5, 63]
doAssert mask[63] == 1
doAssert lowBitsMask[uint64](64) == uint64.high
doAssert 0b11010110'u64[1..3] == 0b011'u64
var count = 0
for sub in submasks(mask):
  doAssert (sub and mask) == sub
  inc count
doAssert count == 16
var emptyCount = 0
for sub in submasks(0'u64):
  doAssert sub == 0
  inc emptyCount
doAssert emptyCount == 1
```

## Recommended API

`maskFromBitIndices[B](positions...)` builds a mask, `bitIndices(mask)` returns set positions in ascending order, `lowBitsMask[B](n)` sets the low n bits, and `submasks(mask)` lazily enumerates submasks. These descriptive names already exist; older `seqToBits`, `bitsToSeq`, `allSetBits`, `subsets(mask)` and `toBitStr` remain available. `toBitString(mask,width)` is the descriptive printing entry.

`mask[i]` reads int 0/1 and assignment accepts 0/1. `mask[first..last]` extracts an **inclusive, nonempty** bit range and moves its low bit to position zero. The result keeps the integer type, including a full-width slice. Low-mask helpers accept both n=0 and n=sizeof(B)*8.

`iterBits(mask)` yields ascending set-bit indices. Existing shorthand `@mask` returns those indices, and `@^positions` constructs an int mask. Named functions are easier to discover in short solutions.

`mask and/or/xor positions` combines with a mask made from the supplied position array; `&` and `|` are existing short forms. Integer `<<` / `>>` follow Nim shl/shr. Keep individual indices and shift operations within the underlying integer's supported bounds. For a full-width low mask use lowBitsMask rather than an unchecked shift expression.

## Enumeration contracts and open item

`submasks(0)` yields zero once. For k set bits, enumeration has 2^k outputs, so a large population count remains infeasible even when the integer fits one word. The returned mask type is preserved, including uint64 with its top bit set. Depend on the set of masks, not an accidental numeric order.

`subsetMasks(positions,B)` (older `subsets(positions,B)`) advances a counter in the supplied position order. Use distinct positions, each within B's width. **Handling duplicate positions remains an unresolved audit contract: the current implementation can cycle and fail to terminate.** Earlier finite-cycle evidence is retained; no normalization/rejection repair is adopted here. Prefer a validated integer mask when the position list may contain duplicates. This warning does not declare that open audit item resolved.

## Bounds, cost and alternatives

Use built-in integer widths of 8/16/32/64 bits. For bit slices require `0 <= first <= last < sizeof(B)*8`, and for printing use width=-1 (full width) or a nonnegative width within that range. The verified signed-enumeration path uses nonnegative values; use an unsigned mask for the top bit.

Individual bit access, slices and low-mask construction are O(1). Building from p positions is O(p); iterBits/bitIndices take O(k) for k set bits, with O(k) result storage only for the materialized sequence. A complete submask enumeration takes O(2^k) counter work and O(k) position storage; its iterator does not materialize all outputs. Printing costs O(width).

Use [Dense BitSet](../structure/dense_bitset.html) for multiple words, and std/bitops for standard integer operations. The compatibility import `atcoder/extra/other/bitutils` is retained. Existing boundary, VM and random-oracle evidence covers the supported paths; the new example runs on Nim 1.6.20/2.2.4/2.2.10.
