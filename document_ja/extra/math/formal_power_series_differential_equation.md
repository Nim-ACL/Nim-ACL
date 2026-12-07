# 形式的べき級数で解く微分方程式

> この例はNim 1.6.20のORCでassertが失敗します。Nim 2.2系を使用してください。

初期値と右辺、その導関数から、解の先頭の係数を求める。

## 最小例

> **Nim版・構成による制約** v0.5.3 の検証で Nim 1.6.20 は失敗しました。 Nim 2.2.4／2.2.10（C++／ORC、チェック有効）では実行できました。

```nim
import atcoder/modint
import atcoder/extra/math/[formal_power_series, formal_power_series_differential_equation, ntt]

type Mint = modint998244353
type FPS = FormalPowerSeries[Mint]
proc g(f: FPS; n: int): FPS = f.pre(n)
proc derivative(f: FPS; n: int): FPS = initFormalPowerSeries[Mint](@[1])
let f = DifferentialEquation(g, derivative, Mint(1), 4)
doAssert f == @[Mint(1), Mint(1), Mint(1)/Mint(2), Mint(1)/Mint(6)]
```

## 仕様と使い分け

`DifferentialEquation(g, gprime, f0, deg)` は `f′=g(f)`、`f(0)=f0` の長さdegの形式的解を求めます。コールバックは級数fと要求長を受け取り、gおよびgの引数に関する導関数を返します。長さを倍増しながら積分・exp・invを使うため、必要な小整数の逆元と対応する畳み込みが必要です。評価回数はO(log deg)段で、コールバックと級数演算の合計が計算量を決めます。代数方程式なら [Newton法](newton_method.html) を参照してください。
