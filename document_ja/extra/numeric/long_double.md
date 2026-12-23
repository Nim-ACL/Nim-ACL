# LongDouble

`atcoder/extra/numeric/long_double` は仮数64ビットの80ビット拡張精度を提供します。十進入力と `'ld` は文字列から直接丸めます。既定の十進出力は最大21有効桁です。`formatDecimal` は有効桁数、`formatFixed` は小数部の桁数を指定します。

C ABIが拡張精度を提供するLinux AMD64ではネイティブ経路を使います。ソフトウェア版には128ビット整数を扱えるコンパイラが必要です。Linux AMD64でも `-d:longDoubleSoftware` で切り替えられます。通常の利用に追加の数値ライブラリは不要です。ソフトウェア経路の十進入力は有効数字128桁まで対応し、基本演算は最近接偶数丸めを使います。NaNのpayloadと浮動小数点例外フラグはAPI契約の対象外です。

```nim
import atcoder/extra/numeric/long_double
let x = 1.000000000000000001'ld
echo formatFixed(sqrt(x), 21)
```
