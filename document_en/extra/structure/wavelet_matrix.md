# WaveletMatrix

`WaveletMatrix` is a static data structure for rank/select-like queries and order statistics on integer sequences.

`CompressedWaveletMatrix` is also provided for coordinate-compressed values.

## Import

~~~nim
import atcoder/extra/structure/wavelet_matrix
~~~

## Types

~~~nim
type WaveletMatrix[T, MAXLOG]
type CompressedWaveletMatrix[T, MAXLOG]
~~~

`MAXLOG` is the bit width of values.

## Constructor

~~~nim
proc initWaveletMatrix[T](v: seq[T], MAXLOG: static[int]): WaveletMatrix[T, MAXLOG]
proc initCompressedWaveletMatrix[T](v: seq[T], MAXLOG: static[int]): CompressedWaveletMatrix[T, MAXLOG]
~~~

## Operations

~~~nim
proc access(wm, k): T
proc rank(wm, x, r): int

proc kth_smallest(wm, p: Slice[int], k): T
proc kth_largest(wm, p: Slice[int], k): T

proc range_freq(wm, p: Slice[int], upper): int
proc range_freq(wm, p: Slice[int], lower, upper): int

proc prev_value(wm, p: Slice[int], upper): T
proc next_value(wm, p: Slice[int], lower): T
~~~

Main meanings:

- `access(k)`: returns `v[k]`
- `rank(x, r)`: counts `x` in `v[0 ..< r]`
- `kth_smallest(l ..< r, k)`: the `k`-th smallest value in `v[l ..< r]`
- `kth_largest(l ..< r, k)`: the `k`-th largest value in `v[l ..< r]`
- `range_freq(l ..< r, upper)`: counts values `< upper` in `v[l ..< r]`
- `range_freq(l ..< r, lower, upper)`: counts values `lower <= x < upper`

With a signed integer type and `MAXLOG == sizeof(T) * 8`, the full range is ordered numerically. The top level in `matrix` stores the inverted sign bit. Access and order statistics return the original values. Narrower raw matrices require nonnegative values that fit in the specified width. Use the compressed matrix for negative values with a narrower width. Range counts accept thresholds outside the stored range, and raw rank supports narrow unsigned types such as `uint8`. These fixes are absent from the v0.5.3 tag.

## Example

<!-- nim-line-numbers -->
~~~nim
let v = @[3, 1, 4, 1, 5, 9, 2, 6]
let wm = initWaveletMatrix[int](v, 4)

doAssert wm.access(0) == 3
doAssert wm.rank(1, 4) == 2
doAssert wm.kth_smallest(0 ..< 8, 0) == 1
doAssert wm.kth_largest(0 ..< 8, 0) == 9
doAssert wm.range_freq(0 ..< 8, 5) == 5
~~~

## CompressedWaveletMatrix

Use `CompressedWaveletMatrix` when values are large or when you want to handle arbitrary ordered values through coordinate compression.

~~~nim
let v = @[100, 10, 100, 50]
let wm = initCompressedWaveletMatrix[int](v, 2)

doAssert wm.access(0) == 100
doAssert wm.rank(100, 4) == 2
~~~

## Complexity

For sequence length `n` and bit width `MAXLOG`:

- build: `O(n MAXLOG)`
- each query: `O(MAXLOG)`
