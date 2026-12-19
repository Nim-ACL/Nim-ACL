# 998244353専用固定底累乗

明示的に initFixedBase998 を呼んだ非零底は63,232要素、252,928 Bの二つの表を持ち、uint64指数を法−1で縮約します。零底は大きな表を持たず、指数0は1、正の指数は0です。未初期化は ValueError。複数底は底ごとに表を持ち、Nimのメモリ管理に従って解放します。大量・広い指数範囲では本方式、少数照会や指数上限が小さい用途、QF・行列では固定底汎用版を検討します。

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
