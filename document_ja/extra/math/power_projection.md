# 級数のべきごとの係数抽出

各iについて f(x)ⁱg(x) の同じ次数の係数をまとめて求める。

## 最小例

```nim
import atcoder/modint
import atcoder/extra/math/[formal_power_series, power_projection, ntt]

type Mint = modint998244353
let f = initFormalPowerSeries[Mint](@[0, 1, 1])
let g = initFormalPowerSeries[Mint](@[1, 1, 0])
doAssert power_projection(f, g) == initFormalPowerSeries[Mint](@[0, 2, 1])
```

## 仕様と使い分け

長さn+1の空でないf、gを渡し、fの定数項を0にします。返り値のi番目は `[x^n] f(x)^i g(x)` です。二変数の積を使って行方向の次数を半分ずつに減らすため、計算量はO(log n)回の二次元畳み込みの合計に依存します。例のようにNTTもimportし、対応する法を選びます。一つの有理級数の係数が必要な場合は [生成関数の係数抽出](coef_of_generating_function.html) と使い分けてください。
