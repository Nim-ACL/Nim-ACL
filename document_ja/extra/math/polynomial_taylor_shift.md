# 多項式のTaylor shift

> この例はNim 1.6.20のORCで期待値に一致しません。Nim 2.2系を使用してください。

係数列fから、多項式 f(x+c) の係数列を求めます。

## 最小実行例

> **Nim版・構成による制約** v0.5.3 の検証で Nim 1.6.20 は失敗しました。 Nim 2.2.4／2.2.10（C++／ORC、チェック有効）では実行できました。

```nim
import atcoder/modint
import atcoder/extra/math/[ntt, formal_power_series]
type Mint = modint998244353
import atcoder/extra/math/polynomial_taylor_shift
let f = initFormalPowerSeries[Mint](@[1, 2, 3])
let shifted = f.taylor_shift(Mint.init(2))
doAssert shifted == initFormalPowerSeries[Mint](@[17, 14, 3])
doAssert f == initFormalPowerSeries[Mint](@[1, 2, 3])
```

## 推奨API

`f.taylor_shift(c)` / `taylor_shift(f,c)` は長さnを維持し、定数cも係数型で渡します。小例は1+2x+3x²をx+2へずらして17+14x+3x²にします。

## 前提条件・注意

既存FormalPowerSeries、NTT backend、階乗cacheを再利用します。おすすめは素数modのModintで、0!から(n-1)!が可逆、通常n<=modが必要です。任意の整数環や一般の浮動小数型で使えるという意味ではありません。backendの変換長・対応mod条件にも従います。入力は変更しません。

空入力には空列を返します。中間結果を得てから直前の係数列を解放することで、Nim 1.6.20のORCでも正しい係数を返します。上記の畳み込みと階乗の前提は引き続き適用されます。

## 計算量・使い分け

階乗cacheの拡張を除きO(M(n))時間・O(n)作業領域。Mは使用backendの畳み込み計算量です。cacheの領域は別に残ります。

[畳み込み・FPS・線形漸化式のガイド](../../guide/polynomials.html) · [検証問題との対応](../../guide/library_checker_coverage.html)
