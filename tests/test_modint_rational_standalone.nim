import atcoder/modint

type Mint = StaticModInt[17]
let value = Mint.init(2) / Mint.init(3)
doAssert value.estimateRational(3) == "2/3"
doAssert Mint.init(-1).estimateRational(3) == "-1/1"
