# GMPの任意精度浮動小数点数

GMPのmpfを使い、ビット精度を選んで四則演算する。

## GMPを必要とする最小例

> 以前の検証では必要なGMPバインディングが利用できませんでした。現行の例は固定バインディングと既存のネイティブGMPを使い、Apple SiliconのNim 1.6.20、2.2.4、2.2.10のrefc・ORCで確認しました。Intel Mac、Linux、Windowsの実行は未確認です。

```nim
import atcoder/extra/other/decimal_gmp

setPrec(160)
let a = newDecimal(3.0)
let b = newDecimal(2.0)
doAssert a / b == newDecimal(1.5)
```

## 仕様と使い分け

`setPrec` は以後の既定精度、`newDecimal` はfloatからの生成、`clone` は独立した値の複製に使います。floatから作ると入力の丸めはすでに済んでいます。精度と計算量はGMPの内部演算に依存します。明示的に解放する低レベルAPIとGC管理値の混用は避けてください。GMPのNim bindingとネイティブライブラリが必要です。固定精度でよければ [Float128](../numeric/float128.html) も選べます。

代入は参照を共有します。同じ精度で独立した値が必要なら `clone` を使います。`finalizeDecimal` で明示解放した値は、別名を含めて利用前に再初期化するか破棄してください。

`bash tools/gmp-binding/prepare.sh /path/to/new-binding` で依存を準備します。通常ソースやExpander出力のコンパイルには `--path:/path/to/new-binding/src` とネイティブGMPの検索先を指定します。既存の `USE_GMP_HEADER` 経路は検証環境でimportに失敗します。正式性能は未測定です。
