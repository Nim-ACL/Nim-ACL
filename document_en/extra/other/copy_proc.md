# Procedure forwarders

Create a new proc value forwarding zero through three arguments.

## Minimal example

```nim
import atcoder/extra/other/copy_proc
proc value(): int = 42
proc add1(a: int): int = a + 1
proc add2(a, b: int): int = a + b
proc add3(a, b, c: int): int = a + b + c
let f0 = copyProc0(value)
let f1 = copyProc1(add1)
let f2 = copyProc2(add2)
let f3 = copyProc3(add3)
doAssert f0() == 42 and f1(4) == 5
doAssert f2(2, 3) == 5 and f3(1, 2, 3) == 6
```

## Recommended API

Use copyProc0/1/2/3 for the corresponding arity. The returned proc calls the original and returns its result; this is not an API for copying an implementation AST/body.

## Preconditions and limitations

Closure environments, reference payloads and external state are not independently cloned. The source callable expression is not guaranteed to be evaluated/captured once; bind it to let first when needed. Ordinary type and calling-convention constraints still apply.

## Cost and alternatives

The wrapper forwards one call. Its inline annotation is not certification that every use eliminates indirect calls, copies or allocations. Do not wrap an already suitable direct proc without a reason.

[Examples with existing APIs](../../guide/api_examples.html) · [Version scope](../../guide/version_compatibility.html)
