# Address-based aliases

`byaddr(name,typ,expr)` takes expr's address once and creates a template alias that dereferences the saved pointer. `typeof(nil)` requests inferred pointer type; otherwise it uses `ptr typ`. The expression must be an addressable lvalue.

No value copy or deep clone is made. The alias retains the original address even if a variable is later reassigned. Reallocation of an underlying sequence, moving/destroying its object, or ending its lifetime can invalidate the pointer. Avoid these while the alias is live. A template that reevaluates the receiver each time has a different contract.

The same module also exports the legacy textual `=&` macro. It is not recommended as a generally hygienic API for arbitrary expressions/tuples; prefer explicit byaddr or normal var parameters. Access after taking the address is O(1).

## Minimal example

```nim
import atcoder/extra/other/reference
var a = @[10, 20, 30]
block:
  byaddr(value, typeof(nil), a[1])
  value += 5
  doAssert a[1] == 25
```
