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
