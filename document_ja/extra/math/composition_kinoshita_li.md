# 形式的べき級数の合成（Kinoshita–Li）

`composition(outer, inner, d)` は `outer(inner(x))` の次数がd未満の係数を返します。

## 最小例

```nim
import atcoder/modint
import atcoder/extra/math/[formal_power_series, composition_kinoshita_li, ntt]

type Mint = modint998244353
let inner = initFormalPowerSeries[Mint](@[0, 1, 1, 0])
let outer = initFormalPowerSeries[Mint](@[1, 2, 3, 0])
let f = composition(outer, inner, 4)
doAssert f == initFormalPowerSeries[Mint](@[1, 2, 5, 6])
```

## 仕様と使い分け

先頭係数が0のinnerと、指定長に収まるouterを使うのが安全です。使用例では法998244353と数論変換を明示しています。変換の最大長は係数型の法に依存します。長さdの畳み込みをM(d)とすると、長さを半分ずつに分ける計算はO(M(d) log d)です。 [もう一方の合成実装](composition.html)は引数順が逆です。
