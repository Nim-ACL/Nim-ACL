# MPFRの多倍長実数・複素数

MPFRの実数を生成し、丸めを伴う実数・複素数演算を行う。

## 使用例

Apple Silicon上のmacOSではインストール済みのMPFR・GMPをライブラリ検索パスからリンクします。検索パス外にある場合はコンパイラのリンクオプションで指定してください。Nim 3版で確認済みです。Intel Mac・Linux・Windowsは実行未確認です。Windowsは従来からC生成時に `clong` の型不一致があります。

```nim
import atcoder/extra/other/decimal_mpfr

let x = newMpfr("1.5")
let y = newMpfr("2")
let result = x * y
doAssert result == 3.0
mpfr_clear(result)
mpfr_clear(y)
mpfr_clear(x)
```

## 仕様と使い分け

`newMpfr` は文字列や浮動小数点値から実数を作り、`newCmpfr` は実部・虚部をまとめます。精度と丸めはMPFR側の設定に従い、任意精度でも一般に誤差はあります。演算の費用は値の精度に依存します。外部依存が不要な固定幅なら [Float128](../numeric/float128.html) を参照してください。

高精度実数には外部MPFRが必要です。剰余計算には別のライブラリを使えます。 [剰余演算にはModint](../../modint.html)
