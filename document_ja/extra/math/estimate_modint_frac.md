# 剰余から小さい分数を推定する

Modint の値と同じ剰余を持つ小さい分数の候補を文字列で表示します。元の計算が想定した値になっているかを調べるデバッグ用です。

## 最小例

```nim
import atcoder/modint
import atcoder/extra/math/estimate_modint_frac

type Mint = modint998244353
doAssert estimate(Mint(2) / Mint(3)) == "2/3"
doAssert estimate(Mint(0)) == "0/1"
```

## 使い方と前提

`estimate(x)` は法 p に対して 1 から床√pまでの分母 d を順に試し、`x*d` の非負剰余が床√p以下となった最初の組を `"分子/分母"` として返します。見つからない場合は `"(estimation failed)"` です。O(√p) 回の剰余演算と定数領域を使います。

素数法の Modint で使うと、列挙した分母に逆元があります。推定には分子の符号や元の有理数を一意に復元する保証はありません。合成数法での候補の可逆性も検査しません。数値を再計算する用途では [Modint](../../modint.html) の演算をそのまま使います。
