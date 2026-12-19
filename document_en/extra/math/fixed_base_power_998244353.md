# Fixed-base powers modulo 998244353

Explicit construction with initFixedBase998 stores 63,232 elements (252,928 payload bytes) for each nonzero base and reduces uint64 exponents modulo p−1. A zero base uses a small table, returning one at exponent zero and zero for positive exponents. An uninitialized table raises ValueError. Distinct bases build independent tables, managed by Nim. Prefer this option for many wide-range queries. Consider the bounded generic option for smaller bounds, fewer queries, QF or matrices.

```nim
import atcoder/modint
import atcoder/extra/math/fixed_base_power_998244353

type Mint = modint998244353
let table = initFixedBase998(Mint.init(17))
let exponent = high(uint64)
doAssert table.pow(exponent) == Mint.init(17) ^ int(exponent mod 998244352)
let zeros = initFixedBase998(Mint.init(0))
doAssert zeros.pow(0) == Mint.init(1)
doAssert zeros.pow(1) == Mint.init(0)
echo "specialized fixed-base example PASS"
```
