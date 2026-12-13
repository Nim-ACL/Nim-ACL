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

## 実数スカラーとの加減算

実数スカラーとの加減算では実部だけが変わります。二項演算の結果は入力と同じ精度で複製した虚部を所有します。代入演算は実部だけをその場で更新します。import後の組み込み型の比較に既存の暗黙変換が影響する場合は、`system` で比較演算子を修飾できます。

```nim
import atcoder/extra/other/decimal_mpfr
var original = newCmpfr(itom(3), itom(4))
let summed = original + 2.0
original -= 1.0
doAssert system.`==`(mpfr_get_d(summed.re, mpfr_rand), 5.0)
doAssert system.`==`(mpfr_get_d(summed.im, mpfr_rand), 4.0)
doAssert system.`==`(mpfr_get_d(original.re, mpfr_rand), 2.0)
doAssert system.`==`(mpfr_get_d(original.im, mpfr_rand), 4.0)
for component in [summed.re, summed.im, original.re, original.im]:
  mpfr_clear(component)
```

## 複素数の整数乗と平方根の主値

`pown(z, n)` は非負整数指数に使います。0乗は 1 + 0i を返し、1乗は入力の各成分の精度を維持した独立の値を返します。2乗以降の乗算は既存の精度・丸め設定に従います。`sqrt(z)` は平方根の主値を返します。負の実軸上では虚部のゼロの符号が分岐切断の側を選びます。

```nim
import atcoder/extra/other/decimal_mpfr

let z = newCmpfr(itom(3), itom(-4))
let principalRoot = sqrt(z)
let squared = pown(principalRoot, 2)
doAssert system.`==`(mpfr_get_d(principalRoot.re, mpfr_rand), 2.0)
doAssert system.`==`(mpfr_get_d(principalRoot.im, mpfr_rand), -1.0)
doAssert system.`==`(mpfr_get_d(squared.re, mpfr_rand), 3.0)
doAssert system.`==`(mpfr_get_d(squared.im, mpfr_rand), -4.0)
for component in [squared.re, squared.im, principalRoot.re, principalRoot.im, z.re, z.im]:
  mpfr_clear(component)
```

## 実数の2引数逆正接

`arctan2(y, x)` はベクトル `(x, y)` が正の実軸となす角を返します。戻り値は現在のMPFRの精度・丸め設定に従います。返されたMPFR値は `mpfr_clear` で解放します。

```nim
import atcoder/extra/other/decimal_mpfr

let y = itom(0)
let x = itom(1)
let angle = arctan2(y, x)
doAssert system.`==`(mpfr_get_d(angle, mpfr_rand), 0.0)
mpfr_clear(angle)
mpfr_clear(y)
mpfr_clear(x)
```

with_valは初期化済みMPFR値とfloatを受け取り、受け手の精度と現在の丸め規則で値を設定します。戻り値は同じ精度の独立した値で、mpfr_clearで個別に解放できます。

## 使用例 — with_val

```nim
import atcoder/extra/other/decimal_mpfr
var inputValue = newMpfr(0.0)
let ownedValue = inputValue.with_val(1.25)
doAssert ownedValue == 1.25 and inputValue == 1.25
mpfr_clear(ownedValue)
doAssert inputValue == 1.25
mpfr_clear(inputValue)
```
