# Curly initialization syntax

For a type t, `t{a,b,...}` expands to `t.init(a,b,...)`. A compatible init must already exist. This is separate from standard object constructors and set literals.

The macro serializes and reparses syntax. Prefer ordinary `Type.init(...)` when complex type expressions, name lookup or other `{}` overloads are involved. Copies, ownership and runtime cost follow the selected initializer; the syntax adds no independent state or container.

## Minimal example

```nim
import atcoder/extra/other/curly_init
type Box = object
  value: int
proc init(_: typedesc[Box], x: int): Box = Box(value: x)
let b = Box{7}
doAssert b.value == 7
```
