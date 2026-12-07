# Slice utilities

> For v0.5.3 avoid stepped ranges at the limits of `int`.

Iterate a slice backward or by a step, and assign selected sequence positions.

## Minimal example

```nim
import atcoder/extra/other/sliceutils
var positions: seq[int]
for i in ((1..8) << 3): positions.add(i)
doAssert positions == @[7,4,1]
var reversed: seq[int]
for i in (1..4).rev(): reversed.add(i)
doAssert reversed == @[4,3,2,1]
var values = @[0,0,0,0,0]
values[(0..4) >> 2] = @[10,20,30]
doAssert values == @[10,0,20,0,30]
```

## Recommended API

`values.index` returns the closed valid-index slice, or `0..-1` for an empty array/sequence. Iterate backward with `rev(a..b)` or `(a..b).rev()`; use the parentheses in UFCS form. `for i in n` yields 0..<n.

`(a..b) >> d` and `(a..b) << d` construct lazy step views. d must be nonzero. A positive >> moves upward; positive << moves downward. A negative d reverses those directions. Positions are aligned from **a**, so `(1..8)<<3` is 7,4,1 rather than 8,5,2. The implementation's view types need not be named by callers.

`low(view)` is the original lower endpoint, and `high(view)` the largest aligned position. Reversed endpoint slices enumerate nothing. Supported built-in signed integer steps include the minimum negative value and small boundary-near slices; enumerating an enormous full domain is still impractical. Unsigned step enumeration remains unsupported.

## Array access, assignment and ownership

`values[l..r]` returns a sequence of those closed-range elements. `values[(l..r)>>d]=rhs` writes in enumeration order. Keep all indices within the underlying array and match rhs length to the number of selected positions. The assignment does not resize the destination.

An rhs openArray may alias the destination. Earlier writes can then affect later reads; this is sequential assignment, not a snapshot operation. Make an independent temporary when the original rhs values must be preserved. Reference payloads retain ordinary Nim sharing semantics.

## Complexity and alternatives

Index/view construction is O(1), enumeration and assignment O(k) for k positions, and extraction takes O(k) time plus O(k) result storage, counting element copies as O(1). Iteration itself uses O(1) state.
