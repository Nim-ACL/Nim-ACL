# 奇数の法での剰余演算（Montgomery Modint）

整数を法で割った余りとして扱い、Montgomery表現で加減乗算を行います。標準の [Modint](../../modint.html) と用途は似ていますが、内部表現と利用できる法が異なります。

## 最小例

```nim
import atcoder/extra/math/modint_montgomery

type Mint = modint_montgomery_998244353
let a = Mint.init(-2)
let b = Mint.init(3)
doAssert (a*b).val() == 998244347
doAssert (b*b.inv()).val() == 1

type DynamicMint = modint_montgomery
DynamicMint.setMod(11)
doAssert (DynamicMint.init(7)*DynamicMint.init(8)).val() == 1
```

## 使い方と前提

`modint_montgomery_998244353` などの固定型を使うか、動的型では使い始めに `setMod` を呼びます。`init` で整数を取り込み、`val` で通常の剰余を取得します。64ビット環境を前提とし、法は正の奇数で `2^30` 未満としてください。動的型の法を変更すると、同じ型識別子の既存の値は新しい法で再解釈できなくなります。

加減乗算は定数回の固定幅演算です。累乗は非負指数を二分累乗で処理します。`inv` は `pow(mod - 2)` を使うため、逆元や除算では素数の法と非零の除数を使ってください。特定の法に合わせた型が必要なら [2⁶¹−1専用Modint](modint61.html) も参照できます。
