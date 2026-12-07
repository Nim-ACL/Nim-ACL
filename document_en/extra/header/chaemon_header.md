# Chaemon Header

Load contest I/O, sequence construction and enumeration.

> **Nim version or configuration restriction** The v0.5.3 check failed with Nim 1.6.20. It ran with Nim 2.2.4, 2.2.10 (C++, ORC, checks enabled).

```nim
include atcoder/extra/header/chaemon_header
```

`nextInt`, `Seq`, `Array`, `permutations`, `combinations`

Use include to expose the contest helpers in the caller scope. Checks are enabled when DO_CHECK is unspecified. Legacy solveProc definitions remain present but are not exercised or modified by this work. See [solution](../other/solution.html) for ordinary-proc solution UI.
