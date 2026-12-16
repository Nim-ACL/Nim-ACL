import atcoder/modint
import atcoder/extra/math/[quadratic_field, ntt_quadratic_field, formal_power_series, chirp_z]

type Q = modint998244353{5}
let root = Q.init(0, 1)
let ratio = (1 + root) / (1 - root)
var values: FPS[Q]
for i in 0 ..< 61:
  values.add(Q.init(i mod 11 + 1, (3 * i + 2) mod 13))

let product = ntt_quadratic_field.multiply(values, values)
doAssert (values * values) == product
var inPlace = values
inPlace *= inPlace
doAssert inPlace == product
doAssert ChirpZ(values, ratio, 1) == @[Q.init(351, 360)]
echo "FPS/Chirp alias regression passed"
