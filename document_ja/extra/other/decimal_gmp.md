# GMPの任意精度浮動小数点数

GMPのmpfを使い、ビット精度を選んで四則演算する。

## GMPを必要とする最小例

> **外部依存・環境制約** GMPと対応するNimバインディングが必要です。 3版とも実行PASSに含めていません。

```nim
import atcoder/extra/other/decimal_gmp

setPrec(160)
let a = newDecimal(3.0)
let b = newDecimal(2.0)
doAssert a / b == newDecimal(1.5)
```

## 仕様と使い分け

`setPrec` は以後の既定精度、`newDecimal` はfloatからの生成、`clone` は独立した値の複製に使います。floatから作ると入力の丸めはすでに済んでいます。精度と計算量はGMPの内部演算に依存します。明示的に解放する低レベルAPIとGC管理値の混用は避けてください。GMPのNim bindingとネイティブライブラリが必要です。固定精度でよければ [Float128](../numeric/float128.html) も選べます。
