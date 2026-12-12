# C-style loop expansion

`For` and `cfor` expand as statements. The initializer runs once. A continue still proceeds through the loop update.

`For(preLoop,condition,postLoop): body` runs preLoop once, then repeats body while condition is true. Before each condition check after the first, postLoop runs. `cfor` is the template entry. Prefer an ordinary Nim while loop when it is sufficient.

A continue proceeds to the next postLoop; break/return skip it. Arguments are syntax expanded at compile time. Declarations in preLoop belong to the expansion's enclosing scope rather than an automatically isolated scope. Exceptions and returns retain normal Nim behavior. Per-iteration auxiliary work is loop control; no sequence or closure is created.

## Minimal example

```nim
import atcoder/extra/other/cfor
var total = 0
For((var i = 0), i < 5, inc i):
  if i == 2: continue
  total += i
doAssert total == 8 and i == 5
```
