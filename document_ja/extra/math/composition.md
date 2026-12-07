# 形式的べき級数の合成（平方根分割）

`composition(inner, outer, d)` は `outer(inner(x))` の次数がd未満の係数を返します。

## 最小例

```nim
import atcoder/modint
import atcoder/extra/math/[formal_power_series, composition]

type Mint = modint998244353
let inner = initFormalPowerSeries[Mint](@[0, 1, 1, 0])
let outer = initFormalPowerSeries[Mint](@[1, 2, 3, 0])
let f = composition(inner, outer, 4)
doAssert f == initFormalPowerSeries[Mint](@[1, 2, 5, 6])
```

## 仕様と使い分け

実験的な実装です。innerとouterを指定長以内とし、使用例ではinnerの定数項を0にしています。長さdに対してO(√d)個のべきの表を作り、係数の行列積にはO(d²)回の係数演算を使います。別にNTTと畳み込みの計算が必要です。 [もう一方の合成実装](composition_kinoshita_li.html)は引数順が逆です。
