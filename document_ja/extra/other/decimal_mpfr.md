# MPFRの多倍長実数・複素数

MPFRの実数を生成し、丸めを伴う実数・複素数演算を行う。

## リンク制約の再現

> **外部依存・環境制約** MPFRと対応するNimバインディングが必要です。 3版とも実行PASSに含めていません。

```nim
import atcoder/extra/other/decimal_mpfr

let x = newMpfr("1.5")
let y = newMpfr("2")
doAssert x * y == newMpfr("3")
```

## 仕様と使い分け

`newMpfr` は文字列や浮動小数点値から実数を作り、`newCmpfr` は実部・虚部をまとめます。精度と丸めはMPFR側の設定に従い、任意精度でも一般に誤差はあります。演算の費用は値の精度に依存します。現行のリンク指定はLinux x86-64の共有ライブラリ絶対パスを含み、macOSの3構成ではリンクできませんでした。外部依存が不要な固定幅なら [Float128](../numeric/float128.html) を参照してください。

高精度実数には外部MPFRが必要です。剰余計算には別のライブラリを使えます。 [剰余演算にはModint](../../modint.html)
