# Short variable-declaration operator

Declare a new var with the existing := syntax; the module keeps its existing warlus spelling.

## Minimal example

```nim
import atcoder/extra/other/warlus_operator
var calls = 0
proc nextValue(): int =
  inc calls
  calls
number := 3
doAssert number == 3
{firstValue, secondValue} := nextValue()
doAssert firstValue == 1 and secondValue == 2 and calls == 2
```

## Recommended API

`x := value` creates var x=value; the single-target form also yields that value. Use ordinary = to update an existing variable. The curly form expands the supplied expression for each target.

## Preconditions and limitations

This is not Python assignment-expression or Go redeclaration semantics. Nim scope/redeclaration rules apply. The example evaluates the right-hand side twice for two curly targets; it is not a shared snapshot. Tuple-form behavior depends on AST shape and is not part of this recommended example.

## Cost and alternatives

For m targets the right-hand side may run m times, with ordinary assignment/ownership costs. Prefer standard var declarations when they already express the task simply.

[Examples with existing APIs](../../guide/api_examples.html) · [Version scope](../../guide/version_compatibility.html)
