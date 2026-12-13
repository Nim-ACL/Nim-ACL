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
import atcoder/extra/other/debug
var calls = 0
proc nextValue(): int =
  inc calls
  calls
debug(nextValue())
doAssert calls == 1
```

## Recommended API and imports

A visible const DEBUG = true enables debug. The module binds its output helpers internally. debugImpl is unconditional. Disabled arguments are not evaluated. Enabled nonliteral arguments are evaluated once, in argument order, before formatting.

## Evaluation and name lookup

The fixed expansion retains the original expression labels and sends values to stderr.

## Cost and alternatives

The disabled branch is removed at compile time; the enabled branch incurs formatting and stderr I/O costs. Keep it separate from the answer written to judge stdout. Standard stderr.writeLine is enough for many simple diagnostics. With no const DEBUG the default is disabled; do not assume command-line defines follow the same lookup rule.
