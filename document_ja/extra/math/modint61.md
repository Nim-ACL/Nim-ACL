# 固定法 2^61−1 の剰余演算（Modint61）

メルセンヌ素数 2^61−1 を固定の法として、整数の加減乗算や逆元を計算します。法を型引数や実行時の値で変える必要がある場合は [Modint](../../modint.html) を使います。

## 最小例

> v0.5.3ではNim 1.6.20の型変換に失敗します。[master の修正コミット](https://github.com/Nim-ACL/Nim-ACL/commit/81e8f9c477d4f0455ade439fd51d9d7fa9ac3af4)ではNim 1.6.20／2.2.4／2.2.10で対象例が通ります。

```nim
import atcoder/extra/math/modint61 as mersenne
type Mint61 = mersenne.modint61

let x = Mint61.init(-1)
let one = Mint61.init(1)
doAssert $(x + one) == "0"
doAssert x * x == one
doAssert Mint61.init(3) * Mint61.init(3).inv() == one
```

## 使い方と前提

`Mint61.init(x)` に整数を渡し、演算子で剰余を計算します。モジュールと型が同名なので、例のようにimportに別名を付けると型を明示できます。`getMod` は固定の法を返します。`inv` と除算には非零の除数、`pow` には非負の指数が必要です。

64ビット環境が前提です。加減乗算は定数回の固定幅演算を使います。累乗は指数のビット長、逆元はEuclidの互除法の反復回数に比例します。掲載例はNim 2.2.4／2.2.10のrefc・ORCで確認済みです。Nim 1.6.20は内部の `uint64` から `uint` への型解決でコンパイルに失敗します。
