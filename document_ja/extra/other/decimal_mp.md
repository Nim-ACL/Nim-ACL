# nim-decimalの多倍長初等関数

十進の多倍長型に円周率や三角関数を追加する。

## nim-decimalを必要とする最小例

> **外部依存・環境制約** 旧実装が参照する固定パスのnim-decimalが必要です。 3版とも実行PASSに含めていません。

```nim
import atcoder/extra/other/decimal_mp

doAssert sin(0.toDecimal) == 0.toDecimal
```

## 仕様と使い分け

旧実装は外部のnim-decimalをホームディレクトリ以下の固定パスから読みます。`toDecimal` で値を作り、`initPrec` で精度を設定し、`sin` や `cos` に渡します。反復回数と計算量は精度と引数に依存します。今回はパスが存在せず3版でimportに失敗しました。バイナリ多倍長の [Decimal GMP](decimal_gmp.html) とは係数型が異なります。
