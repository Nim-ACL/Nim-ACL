# Legacy run-length compression

Group consecutive equal values into `(c,n)` pairs. For strings, c is a byte character and n is its run length.

## Minimal example

```nim
import atcoder/extra/string/run_length_compress
let runs = encode("aaabbc")
doAssert runs == @[(c: 'a', n: 3), (c: 'b', n: 2), (c: 'c', n: 1)]
doAssert decode(runs) == "aaabbc"
doAssert encode("").len == 0
doAssert decode(encode(@[1, 1, 2, 1])) == @[1, 1, 2, 1]
```

## Contracts and API choice

`encode(string)` and `encode(seq[T])` group adjacent equal elements. Separated equal values remain separate runs; empty inputs return an empty sequence. String processing uses bytes, not Unicode code points.

The character overload of `decode` returns a string. The generic sequence overload uses the legacy repeat operation when applicable. Other element types, including integers, are repeated as elements. In particular, a run of string elements becomes one concatenated string: `decode(@[(c:"ab", n:2)]) == @["abab"]`, not `@["ab","ab"]`. Counts must be nonnegative and the expanded size must fit both int and available memory.

Encoding N values takes O(N) time and O(R) result space for R runs. String decoding is proportional to expanded length; generic decoding also depends on the cost of T's repeat and copy operations.

For new code prefer [run_length_encoding](../algorithm/run_length_encoding.html): `runLengthEncode`, `runLengthDecode`, and `runLengthDecodeString` accept open arrays and give explicit element-repetition semantics. The legacy import and `c,n` field names remain compatible.
