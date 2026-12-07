# 剰余上の二次元畳み込み（2D NTT）

二次元配列を二変数多項式の係数表とみなし、その積を求めます。対応するModintでは数論変換を使い、浮動小数点の丸め誤差はありません。

## 最小例

```nim
import atcoder/extra/math/[fps, fft2d]

type Mint = modint998244353
let a = @[initFormalPowerSeries[Mint](@[1, 2]),
          initFormalPowerSeries[Mint](@[3, 4])]
let b = @[initFormalPowerSeries[Mint](@[5, 6])]
let c = multiply2d(a, b)
doAssert c == @[initFormalPowerSeries[Mint](@[5, 16, 12]),
                initFormalPowerSeries[Mint](@[15, 38, 24])]
```

## 使い方と前提

`multiply2d(a,b)` が通常の入口です。各入力は行長が揃った矩形で、非空なら出力の形は `(Ha+Hb-1, Wa+Wb-1)` です。入力の高さまたは幅が0なら空を返します。小さい入力には全係数対を足す素朴法、細長い形には軸を分けた方式を選びます。`multiply2d_naive` は検算にも使えます。

`fft2d`／`ifft2d` は入力をその場で変換します。高さ H、幅 W はともに正の二の冪で、係数型の変換が両方の長さを扱える必要があります。この変換の時間は O(HW(log H + log W))、作業列は O(H) です（NTT backendの領域は別）。畳み込みの費用は選択された方式・パディングに依存します。一次元なら [Convolution](../../convolution.html) を使います。
