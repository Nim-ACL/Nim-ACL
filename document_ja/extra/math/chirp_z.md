# 等比点での多項式評価（Chirp Z）

> v0.5.3 では単独importに制約がありました。[81e8f9c4](https://github.com/Nim-ACL/Nim-ACL/commit/81e8f9c477d4f0455ade439fd51d9d7fa9ac3af4)で修正済みです。

多項式 f と初項 A、公比 W から、f(A)、f(AW)、…、f(AW^(N−1)) を順に求めます。評価点が等比数列のときに使います。

## 最小例

```nim
import std/algorithm
import atcoder/extra/math/[fps, chirp_z]

type Mint = modint998244353
let f = initFormalPowerSeries[Mint](@[1, 1, 1])
# f(2), f(6), f(18)
doAssert ChirpZ(f, Mint(3), 3, Mint(2)) ==
  initFormalPowerSeries[Mint](@[7, 43, 343])
doAssert ChirpZ(f, Mint(0), 3, Mint(2)) ==
  initFormalPowerSeries[Mint](@[7, 1, 1])
doAssert f == initFormalPowerSeries[Mint](@[1, 1, 1])
```

## 使い方と前提

`ChirpZ(f, W, N, A)` は長さ N の係数列を返します。A を省略した形では A=1、N を省略または −1 にすると f の長さを使います。N は −1 または非負とします。N=0 なら空列、係数が空なら N 個の零を返します。W=0 の場合、最初の点だけが A、以降は0です。

W≠0 では W の逆元と、係数型・法・長さに対応する [畳み込み](../../convolution.html) が必要です。係数長を M とすると線形に O(M+N) 個の項を準備し、長さ M と M+N の畳み込みを1回使います。小数の近似評価や任意の点集合とは使い分け、等比でない点の評価には [多点評価](multipoint_evaluation.html) を参照してください。

Nim 1.6.20 ORCのFPS乗算の破棄順序は、61係数・1評価点の回帰で確認しています。

高速経路は比が単元であり、畳み込みの変換容量が足りる場合に使えます。非零の非単元比を含む幾何点でも評価自体は定義できます。必要なら呼出し側で各点をHorner法で評価でき、次数D・M点の計算量はO((D+1)M)です。
