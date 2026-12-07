# Tuple Index (private prototype)

This file contains private comparison macros. It is not a stable public module or a compatibility entry.

## Use the public module

```nim
import atcoder/extra/other/tuple_indexing
```

Use [Tuple Indexing](tuple_indexing.html) for nested-container access. The catalogue's copyable import points to that public alternative.

## Retained research status

The prototype path is `atcoder/extra/other/tuple_index`. Its indexing macros have no export marker. Saved Nim 2.2.4/2.2.10 results fail on import with `cannot evaluate at compile time: aType`; there is no public indexing API to demonstrate here.

An earlier import-only repair also failed when indexing after include. That rejected implementation is not retried, and the source is unchanged. Exporting or stabilizing an include-only interface requires a separate contract decision. This entry keeps its existing URL within the 280-row index; it must not be counted as an available public interface.
