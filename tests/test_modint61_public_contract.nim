import atcoder/extra/math/modint61 as mersenne

type Mint = mersenne.modint61
const p = (1'u64 shl 61) - 1

doAssert mersenne.ATCODER_MODINT61_HPP == 1
doAssert Mint.getMod() == p.uint
let zero = Mint.init(0)
let one = Mint.init(1'u32)
let two = Mint.init(2.int32)
let signedLow = Mint.init(low(int))
let narrowLow = Mint.init(low(int32))
let unsignedHigh = Mint.init(high(uint64))
doAssert two.getMod() == p.uint
doAssert $signedLow == "2305843009213693947"
doAssert $narrowLow == "2305843007066210303"
doAssert $unsignedHigh == "7"
doAssert zero < one and not (one < zero)
doAssert mersenne.`!=`(one, two) and Mint.init(p + 1) == one
doAssert -zero == zero and -one + one == zero
doAssert one + one == two and two - one == one
doAssert two * two == Mint.init(4)
doAssert two.pow(10) == Mint.init(1024)
doAssert zero.pow(0) == one
doAssert two * two.inv() == one and two / two == one
var x = unsignedHigh
x += one
doAssert x == Mint.init(8)
x -= two
doAssert x == Mint.init(6)
x *= two
doAssert x == Mint.init(12)
x /= two
doAssert x == Mint.init(6)
echo "MODINT61_PUBLIC_API_OK"
