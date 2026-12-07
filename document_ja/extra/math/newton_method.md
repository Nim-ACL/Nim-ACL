# べき級数方程式のNewton法

> Nim 1.6.20のORCではこの例が実行時に失敗します。Nim 2.2系を使用してください。

べき級数 F の定数項を初期解とし、方程式 G(F)=0 を満たす側へ係数の精度を伸ばします。例では F²=1+x を定数項1から解きます。Nim 2.2.4・2.2.10 のrefc/ORCと、Nim 1.6.20のrefcで動作を確認しました。現行のNim 1.6.20 ORCではこの例が逆数の定数項検査で失敗します。

## 最小例

> **Nim版・構成による制約** v0.5.3 の検証で Nim 1.6.20 は失敗しました。 Nim 2.2.4／2.2.10（C++／ORC、チェック有効）では実行できました。

```nim
import atcoder/extra/math/[fps, newton_method]

type Mint = modint998244353
type Series = FormalPowerSeries[Mint]

let a = initFormalPowerSeries[Mint](@[1, 1])
proc equation(f: Series, d: int): tuple[g, dgdf: Series] =
  ((f * f - a).pre(d), f * Mint(2))

let f = newtonMethod(equation, Mint(1), 6)
doAssert f.len == 6
doAssert (f * f).pre(6) == initFormalPowerSeries[Mint](@[1, 1, 0, 0, 0, 0])
```

## 使い方と前提

`newtonMethod(calc_g, f0, deg)` の `deg` は返す係数数です。callback は現在の F と必要な長さの目安 d を受け、G(F) と F に関する偏微分を返します。単純根では初期定数項が方程式を満たし、偏微分の定数項が可逆であることを確認します。係数の演算には [形式的べき級数](formal_power_series.html) の制約が適用されます。

長さを半分にした解から伸ばすので、段階は O(log deg) 回です。時間は callback、各段階の級数の逆数・乗算に依存します。一般の非単純根での収束や成功判定は提供しません。単なる平方根なら [平方根の専用API](formal_power_series_sqrt.html) も使えます。
