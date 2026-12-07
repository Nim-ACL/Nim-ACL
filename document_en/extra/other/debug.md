# Conditional debug output

Enable with const DEBUG and write expression labels/values to stderr.

## Disabled example

```nim
import atcoder/extra/other/debug
var calls = 0
proc nextValue(): int =
  inc calls
  calls
debug(nextValue())
doAssert calls == 0
```

## Enabled example

```nim
const DEBUG = true
import std/terminal
import atcoder/extra/other/[debug, inf]
var calls = 0
proc nextValue(): int =
  inc calls
  calls
let value = nextValue()
debug(value)
doAssert calls == 1
```

## Recommended API and imports

`debug(values...)` expands only when const DEBUG=true is visible. Current parseStmt-generated code refers to caller-visible styledWriteLine/fgYellow/infRepr; the enabled example therefore imports std/terminal and inf too. debugImpl is the unconditional lower-level macro.

## Evaluation and name lookup

Disabled arguments are not evaluated. Enabled infRepr is a template with no once-only guarantee; the tested finite signed-int expression ran three times. Bind side-effectful expressions to let before logging. To avoid that calculation when debugging is disabled, put the let itself inside when DEBUG. Re-parsing a modified repr string does not guarantee general macro hygiene or unchanged embedded literals.

## Cost and alternatives

The disabled branch is removed at compile time; the enabled branch incurs formatting and stderr I/O costs. Keep it separate from the answer written to judge stdout. Standard stderr.writeLine is enough for many simple diagnostics. With no const DEBUG the default is disabled; do not assume command-line defines follow the same lookup rule.
