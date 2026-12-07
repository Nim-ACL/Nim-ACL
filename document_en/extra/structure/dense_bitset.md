# Dense BitSet

> For fixed-size bitsets in v0.5.3, pass an integer that fits the declared width.

Store many Boolean flags in 64-bit words and process them with bulk bit operations.

## Minimal example

```nim
import atcoder/extra/structure/dense_bitset
var bits = initDynamicBitSet(130)
for i in [3, 64, 129]: bits[i] = 1
doAssert bits.count == 3 and bits.firstSetBit == 3
doAssert bits.fastLog2 == 129
let shifted = bits shl 1
doAssert shifted.count == 2 and shifted[4] == 1 and shifted[65] == 1
var detached = bits
detached[3] = 0
doAssert bits[3] == 1
```

## Construction and point access

Import `atcoder/extra/structure/dense_bitset`. `BitSet[N]` has compile-time length; use N>=1. Construct zero bits with `initBitSet[N]()` or `BitSet[N].init()`, and all-one bits with `initBitSet1(N)` / `BitSet[N].init1()`. Existing descriptive aliases `initFullBitSet[N]()` and `initFullDynamicBitSet(N)` remain available.

`initDynamicBitSet(n)` / `initDynamicBitSet1(n)` choose the length at runtime, including zero. Runtime-sized does not mean an existing value can be resized. Dimensions/allocation arithmetic must fit int and available memory.

`initBitSet[N](integer)` converts through uint64, retains its low min(N,64) bits, sets higher logical bits to zero and discards bits outside the logical size. The call-operator machinery stays inside the library; callers use the same constructor syntax on the three tested Nim versions.

`bits[i]` returns int 0 or 1; `bits[i]=0/1` requires `0 <= i < getSize()`. Static data is public, but writing nonzero padding bits directly bypasses the supported invariant.

## Bulk operations and searches

Use `not`, `and`, `or`, `xor`, and the in-place forms `and=`, `or=`, `xor=` on equal types/logical lengths. Shift with `shl`/`shr`; ordinary nonnegative counts keep the length and discard bits moving out of range. A shift by at least the logical length clears the result. Internal signed-count reversal must not overflow int.

`any`, `all` and `count` test/count logical bits. `firstSetBit` returns the smallest set-bit index or the logical length when none exists. `fastLog2` returns the largest index or -1. For a zero-length dynamic value, all is true, any false and count zero.

`<` / `<=` compare equal-length bitsets as nonnegative integers, examining high words first. `toStr()` prints the full logical width, high bits first; `toStr(width)` selects the low width characters, requiring `0 <= width <= getSize()`.

## Ownership, padding and cost

Assignment copies values: modifying a copied DynamicBitSet does not modify the original. This costs O(W) for W=ceil(N/64) words. Point access is O(1); construction, logical operations, shifts, searches, comparisons and aggregate tests take O(W). String conversion takes O(N). Very large static arrays can put pressure on stack/object storage; choose a runtime allocation where appropriate.

Normal constructors and operations keep unused trailing bits out of observable results. Direct writes to `BitSet.data` can violate this: count, comparison and right shifts currently do not uniformly repair arbitrary dirty padding. The direct-write contract remains an audit item; do not treat it as a supported way to inject extra bits.

## Alternatives and verification

For one machine-word mask use [bitmask utilities](../bit/bitmask.html) or std/bitops. Compare std/packedsets for sets of ordinal values. Dense bitsets are useful for subset-sum shifts, adjacency masks and many flags processed together.

The legacy import `atcoder/extra/other/bitset` remains a compatibility shim. Existing random-array regressions cover word boundaries, padding, shifts and value copies; the example above is also executed on Nim 1.6.20/2.2.4/2.2.10. That is distinct from a full API/backend certification.
