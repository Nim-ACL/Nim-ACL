# Interactive output and simulated replies

> Use the interfaces shipped with v0.5.3. Entries marked unavailable in the index are not shipped in this release.

Flush a query immediately and use Judge blocks to supply replies in test mode.

## Verified output example

```nim
import std/strutils
import atcoder/extra/other/interactive

const DO_TEST = false
solveInteractive query():
  askEcho("? ", 1)

query()
```

## Contract and alternatives

`solveInteractive` defines `askEcho`, which concatenates its arguments, writes a newline and flushes. Add any spaces explicitly. With `DO_TEST` enabled, `Judge` sections are expanded and a POSIX pipe replaces standard input. This example verifies production-mode output only. Cost depends on output length and the number of rounds. For token input alone, use [Interactive Reader](interactive_reader.html).
