# Local validation of captured output

Capture solution output in a stream and check it locally.

## Verified capture example

> **Input or runtime setup** The example uses an output-capture stream. This example was excluded from the batch run.

```nim
import std/[streams, strutils]

proc toStr[T](value: T): string = $value
const DEBUG = true
include atcoder/extra/other/special_judge

echo 7
check:
  doAssert strm.readLine() == "7"
```

## Contract and alternatives

Define `DEBUG = true` before `include`. The module’s `echo` writes to stdout and the stream, and `check` rewinds before running the supplied body. Provide `streams`, `strutils` and a `toStr` conversion as shown. Memory is proportional to captured output. The caller supplies the actual acceptance test. See [interactive output and simulated replies](interactive.html) for a reply protocol.
