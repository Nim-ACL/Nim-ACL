# 浮動小数点の許容誤差と比較

実数型ごとの許容誤差、π、無限大を保持し、誤差を考慮して値や区間を比較します。

## 最小実行例

```nim
import atcoder/extra/other/floatutils
let saved = float.getEPS()
float.setEPS(1e-10)
doAssert 1.0 =~ (1.0 + 1e-11)
doAssert 1.0 <~ 2.0
doAssert valid_range(0.0, 1e-11)
let epsilon = machineEpsilon(float)
doAssert 1.0 + epsilon == 1.0
doAssert 1.0 + 2.0 * epsilon > 1.0
float.setEPS(saved)
```

## 推奨API

`float.getEPS()` / `float.setEPS(eps)`、`getPi`、`getINF`を使います。`=~`, `!=~`, `<~`, `>~`, `<=~`, `>=~`は既存の近似比較です。floatの初期EPSは1e-9、float32は1e-7。通常の整数・文字列から実数へのconverterもimportされ、overload解決へ影響し得ます。

## 前提条件・注意

`=~`は絶対差<EPS、`!=~`は絶対差>EPSなので、差がEPSと等しい場合は両方falseです。近似比較を厳密な全順序やsort用の比較と同一視しません。valid_rangeは短い絶対幅、または同符号で十分短い相対幅を判定します。NaN・無限端点や不適切なEPSを二分探索へ渡さないでください。

## 計算量・使い分け

比較・parameter参照はO(1)。machineEpsilonは1+eps==1となった最初の半減値を返すため、通常定義される最小の1増分そのものではありません。getParametersは古い別のtuple格納先で、現在のgetEPS/setEPSが使うstaticVarとは別です。estimateRationalはn個の分母を試して進展をstdoutへ出す補助関数。独自のReal型のinitPrecは追加の演算・π生成と有限精度を必要とします。

[既存APIの使用例](../../guide/api_examples.html) · [バージョンの検証範囲](../../guide/version_compatibility.html)
