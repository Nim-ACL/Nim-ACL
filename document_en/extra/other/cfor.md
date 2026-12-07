# C-style loop expansion

**Direct `For` calls in the current baseline fail to compile on Nim 1.6.20/2.2.4/2.2.10 with C++ refc checked.** The expanded statements receive an “expression has no type” diagnostic. This is inherited, not a new regression; a body fix and full-profile validation have not been performed. The minimal example is a working handwritten-while control.

The following describes API intent, not certified behavior. `For(preLoop,condition,postLoop): body` runs preLoop once, then repeats body while condition is true. Before each condition check after the first, postLoop runs. `cfor` is the template entry. Prefer an ordinary Nim while loop when it is sufficient.

A continue proceeds to the next postLoop; break/return skip it. Arguments are syntax expanded at compile time. Declarations in preLoop belong to the expansion's enclosing scope rather than an automatically isolated scope. Exceptions and returns retain normal Nim behavior. Per-iteration auxiliary work is loop control; no sequence or closure is created.

## Minimal example

```nim
import atcoder/extra/other/cfor
var i, total: int
while i < 4:
  total += i
  inc i
doAssert total == 6 and i == 4
```
