# 実数係数の畳み込み（FFT）

二つの実数列を多項式の係数とみなし、積の係数を浮動小数点数で求めます。結果には丸め誤差があるので、比較は許容誤差を使います。

## 最小例

```nim
import atcoder/extra/math/fft

let c = multiply(@[1.0, 2.0], @[3.0, 4.0])
doAssert c.len == 3
for i, expected in [3.0, 10.0, 8.0]:
  doAssert abs(c[i] - expected) < 1.0e-9
```

## 使い方と前提

通常は `multiply(a,b)` を使います。両入力を非空とし、戻り値の長さは `a.len + b.len - 1` です。低水準の `fft(a)` と `ifft(spectrum, float)` は非空かつ長さが二の冪の列を対象とし、逆変換は実部を返します。スペクトルを直接掛ける `dot` は同じ長さを前提とします。

出力長以上の最小の二の冪を L とすると、時間 O(L log L)、作業領域 O(L) です。FFTの公開手続きはモジュール内の可変キャッシュを共有します。呼出しを同時実行する用途は想定しません。整数係数や剰余上の厳密な値が必要なら [Convolution](../../convolution.html) を使います。
