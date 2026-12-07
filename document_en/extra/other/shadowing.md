# Local variable shadowing

`shadow(x,y,...)` expands each selected identifier to `var x = x`: a mutable local initialized from an outer value. An explicit nested block makes the scope difference clear.

This is not an alias for an arbitrary expression. The initializer is evaluated at declaration and follows normal Nim copy rules; ref objects remain references, not deep snapshots. Same-scope collisions and macro-generated names follow ordinary name resolution. Runtime work is exactly the corresponding variable initialization. Field aliases and implicit self are different features.

## Minimal example

```nim
import atcoder/extra/other/shadowing
let x = 3
block:
  shadow x
  inc x
  doAssert x == 4
doAssert x == 3
```
