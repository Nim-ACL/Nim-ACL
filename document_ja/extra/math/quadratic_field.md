# 二次拡大の元（Quadratic Field）

剰余係数の組で a+b√d を表し、√d の二乗を d に置き換えて計算します。平方根の浮動小数点近似は必要ありません。

## 最小例

> **Nim版・構成による制約** v0.5.3 の検証で Nim 1.6.20 は失敗しました。 Nim 2.2.4／2.2.10（C++／ORC、チェック有効）では実行できました。

```nim
import atcoder/modint
import atcoder/extra/math/quadratic_field

type
  Mint = modint998244353
  E = QF[Mint, 3]

let r = E.init(0, 1)
let x = E.init(2, 1)
doAssert (r * r).a == Mint(3)
doAssert (r * r).b == Mint(0)
let unit = x * x.inv()
doAssert unit.a == Mint(1) and unit.b == Mint(0)

let c = Mint.init(4)
let sum = x + c
let diff = c - x
doAssert sum.a == Mint.init(6) and sum.b == Mint.init(1)
doAssert diff.a == Mint.init(2) and diff.b == Mint.init(-1)
```

## 使い方と前提

`QF[T,d]` の T は係数型、d はコンパイル時の整数です。`E.init(a,b)` で二つの成分を初期化し、公開フィールド `a`・`b` で係数を取得できます。加減算と乗算は係数型の演算だけで行います。逆元と除算にはノルム a²−db² の逆元が必要です。

剰余体で d が平方非剰余なら二次拡大体になります。このモジュールは d の平方非剰余性を検査しません。d が平方剰余の場合は非零でも逆元を持たない元があります。`pow` は非負整数指数を使います。加減乗算は定数回の係数演算、逆元には係数型での逆元計算、累乗には指数に対し対数回の乗算が必要です。

係数型の値と混ぜて加減乗除する場合は、左右どちらの順序でも呼び出せます。除算の分母には逆元が必要です。

既存の展開上の制約として、Modintとの併用をplain/embedで展開すると `get_pow2_root` の宣言が衝突する構成があります。その構成では通常のimportまたはモジュール境界を保つbundleを使えます。

実数係数の近似畳み込みには [FFT](fft.html)、通常の剰余係数列には [NTT](ntt.html) を参照してください。

現行の型付きコンストラクタはNim 1.6.20でも利用できます。Nim 1.xの変換バックエンドは `get_pow2_root_typed(E)` で拡大体の根を解決できます。

### 係数型ごとの構築と表示

`QF[float64, 5].init(3.0)` は第2係数に零を使います。独自型では係数を2つ明示できます。零の構築・比較に使える演算と、積・逆元に必要な演算は別です。`$` は利用可能な係数表示を使い、Modintの既存出力形式を維持します。BigIntを使う場合は整数係数の加減乗算を用途とし、一般の除算は仮定しません。
