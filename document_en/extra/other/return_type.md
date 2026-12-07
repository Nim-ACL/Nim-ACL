# Return-kind enumeration

`ReturnType` contains `Length=0`, `Index=1`, `Value=2`, and `IndexAndValue=3`. It lets a consuming API distinguish length, index, value, and an index/value pair.

Importing this module does not perform a search or convert a result. The consuming routine must support the selected kind; consult that routine's contract. Construction and comparison are O(1), with no container or callback allocation.

## Minimal example

```nim
import atcoder/extra/other/return_type
let kind = ReturnType.IndexAndValue
doAssert ord(kind) == 3
doAssert ReturnType.Length != ReturnType.Value
```
