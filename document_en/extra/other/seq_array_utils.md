# Existing Seq and Array utilities

> Use the interfaces shipped with v0.5.3. Entries marked unavailable in the index are not shipped in this release.

This module provides the existing `Seq`, `Array` and operator forms. Existing syntax and behavior are retained.

<!-- nim-test: legacy -->
```nim
import atcoder/extra/other/seq_array_utils
let empty = Seq[int]
let defaults = Seq[2, 3: int]
var initialized = Seq[2, 3: 7]
initialized[0][0] = 9
doAssert empty.len == 0
doAssert defaults[1][2] == 0
doAssert initialized[1][0] == 7
doAssert ([2, 3] @ 0) == defaults
var fixed = Array[2, 3: 0]
doAssert fixed[1][2] == 0
```

`Seq[T]` creates an empty sequence; `Seq[n: T]` uses type defaults; `Seq[n, m: expression]` creates nested sequences.
The initializer is evaluated for each element, while an inner length may be evaluated once per row.
`Array` and `@@` create fixed-size arrays whose dimensions follow Nim array type constraints.
Existing reference values retain ordinary Nim sharing.

They evaluate each length once, so check side effects before migrating dimension expressions.
Standard `newSeq` and `newSeqWith` remain available for one-dimensional code.
