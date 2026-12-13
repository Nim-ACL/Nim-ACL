# GMP多倍長実数の初等関数

GMPの多倍長実数で円周率や指数・三角関数を計算する。

## GMP bindingがない環境での再現

> 以前の検証では必要なGMPバインディングが利用できませんでした。現行の例は固定バインディングと既存のネイティブGMPを使い、Apple SiliconのNim 1.6.20、2.2.4、2.2.10のrefc・ORCで確認しました。Intel Mac、Linux、Windowsの実行は未確認です。

```nim
import atcoder/extra/other/[decimal, decimal_gmp]

Decimal.initPrec(160)
doAssert sin(newDecimal(0.0)) == newDecimal(0.0)
```

## 仕様と使い分け

`calcPi`、`initPrec`、`exp`、`sin`、`cos` を提供します。`decimal_gmp` の精度を演算開始前に決め、変数や定数を同じ設定で用意します。収束判定は項が変化しなくなるか、内部の閾値を下回るまで繰り返す実装です。時間は精度、入力、反復回数に依存します。四則演算や精度の設定は [Decimal GMP](decimal_gmp.html) を参照してください。

`bash tools/gmp-binding/prepare.sh /path/to/new-binding` で依存を準備します。通常ソースやExpander出力のコンパイルには `--path:/path/to/new-binding/src` とネイティブGMPの検索先を指定します。既存の `USE_GMP_HEADER` 経路は検証環境でimportに失敗します。正式性能は未測定です。

`Decimal.initPrec` はπを使う三角関数より先に呼びます。低レベルの `setPrec` はGMPの既定精度だけを変更します。
