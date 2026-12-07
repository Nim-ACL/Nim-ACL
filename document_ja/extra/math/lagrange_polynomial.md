# 等間隔点からの多項式評価

`lagrange_polynomial(y,t)`は0,1,...,N（N=y.len-1）での値から、次数N以下の多項式のtでの値を計算します。任意のx座標の補間や係数seqの構築ではありません。

非空のy、非負の整数tを渡します。0≤t≤Nならy[t]をそのまま返します。係数型は[combination](combination.html)の逆階乗を使える必要があり、素数mod pならN<pで各分母が可逆であることが必要です。合成数mod・同じ剰余に重なる補間点を一般に扱うものではありません。

cache構築を除いてO(N)時間、積のprefix/suffixにO(N)領域です。初回の逆階乗cache拡張も考慮してください。任意点の補間はpolynomial_interpolationやsubproduct tree、既知係数の評価はHorner法などを使い分けます。

## 最小例

```nim
import atcoder/modint
import atcoder/extra/math/lagrange_polynomial
type Mint = modint998244353
let y = @[Mint(0), Mint(1), Mint(4), Mint(9)]
doAssert lagrange_polynomial(y, 10) == 100
doAssert lagrange_polynomial(y, 2) == 4
```
