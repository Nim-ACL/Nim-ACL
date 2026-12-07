# GMP多倍長実数の初等関数

GMPの多倍長実数で円周率や指数・三角関数を計算する。

## GMP bindingがない環境での再現

> **外部依存・環境制約** GMPと対応するNimバインディングが必要です。 3版とも実行PASSに含めていません。

```nim
import atcoder/extra/other/[decimal, decimal_gmp]

setPrec(160)
doAssert sin(newDecimal(0.0)) == newDecimal(0.0)
```

## 仕様と使い分け

`calcPi`、`initPrec`、`exp`、`sin`、`cos` を提供します。`decimal_gmp` の精度を演算開始前に決め、変数や定数を同じ設定で用意します。収束判定は項が変化しなくなるか、内部の閾値を下回るまで繰り返す実装です。時間は精度、入力、反復回数に依存します。3版でGMPのNim bindingを読み込めず、数値結果は未確認です。四則演算や精度の設定は [Decimal GMP](decimal_gmp.html) を参照してください。
