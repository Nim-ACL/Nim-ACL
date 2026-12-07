# Legacy coordinate compression

Combine sequences, remove duplicate values with a hash set, and sort the distinct values. The result has the same representation as `seq[T]`; the `Compress` type name itself is private.

## Minimal example

```nim
import atcoder/extra/other/compress
var c = initCompress[int](@[100, -5, 100], @[7, -5])
doAssert c == @[-5, 7, 100]
doAssert c{7} == 1
doAssert c.val(2) == 100
c.add -10
c.build()
doAssert c == @[-10, -5, 7, 100]
```

## API and contracts

- `initCompress[T](a: varargs[seq[T]])` concatenates the inputs and builds the sorted distinct sequence. No arguments produce an empty sequence.
- `build(v)` also accepts an ordinary `seq[T]`. It finishes a separate result before replacing `v`, preserving the adopted ORC ownership fix.
- `id(c,x)` / `c{x}` use standard `binarySearch`; a missing value triggers `assert` with `Error: No such value:` and the value. With assertions disabled, the result is `-1`.
- `val(c,i)` is ordinary `c[i]`, with the same bounds checks. Keep `c` sorted before searching.

Construction needs hashing, equality and ordering. Checked missing-value diagnostics also require `$` for the element type. For total length n and u distinct values, expected construction cost is O(n + u log u), search O(log u), access O(1). The result uses O(u) space; concatenation and the hash set need O(n + u) temporary space. Hash-set capacity is based on the original input length.

## Choosing an API

[CoordinateCompression](../algorithm/coordinate_compression.html) is an object with public `values`. Its sorting-based construction is O(n log n), needs no hash, and supports boundary searches using `<`. These are intentionally different representations and contracts. If an ordinary sorted sequence with duplicates is passed to legacy `id`, standard binary search need not select the first equal position; the newer `indexOf` does.

Regression coverage: `test_compress_contract.nim`, `test_compress_legacy_standalone.nim`, `test_compress_header.nim`; the existing benchmark is `tools/bench_compress.nim`.
