# Integer square root

`sqrt_int(s)` returns floor(sqrt(s)) for a nonnegative int, without converting to floating point. It chooses a bit-based initial estimate and applies integer Newton iteration. Zero and one work. Negative input is outside the square-root contract; the current source simply returns s when s≤1 rather than validating it.

With unit-cost machine-integer division it uses O(log log(s+2)) updates and O(1) storage. Checking `(r+1)*(r+1)` near the type limit can itself overflow; use quotient comparisons as below. Use standard sqrt for a real approximation, or compare the representable r*r to s to test a perfect square.

## Minimal example

```nim
import atcoder/extra/math/sqrt_int
doAssert sqrt_int(0) == 0
doAssert sqrt_int(15) == 3
doAssert sqrt_int(16) == 4
let r = sqrt_int(int.high)
doAssert r <= int.high div r
doAssert r + 1 > int.high div (r + 1)
```
