# Decompression of zlib and gzip data

Decode a zlib or gzip byte string using the zlib library.

## Example

> **External dependency or environment requirement** Requires libz.so.1. Loading it failed in the macOS test environment. No successful run is recorded for any of the three versions.

```nim
import atcoder/extra/other/uncompress

let compressed = "\x78\x9c\x4b\x4c\x4a\x06\x00\x02\x4d\x01\x27"
doAssert uncompress(compressed) == "abc"
```

## Contract and alternatives

`uncompress` accepts compressed bytes and a length, or a Nim string. It returns the decoded bytes and grows its output buffer as needed. Time depends on compressed and decompressed sizes, and memory is proportional to output size. On macOS, the module loads the system `libz.1.dylib`. Other environments retain the existing `libz.so.1` lookup. A compatible zlib is required at runtime.
