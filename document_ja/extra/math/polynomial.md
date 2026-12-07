# 小次数の素朴多項式

`poly[T] = seq[T]`へ加減算・素朴積・scalar積・Horner評価・積分を追加する小さなmoduleです。nttや高度なFPS演算をimportしません。

## 最小例

```nim
import atcoder/modint
import atcoder/extra/math/polynomial
let a: poly[int] = @[1, 2]
let b: poly[int] = @[3, 4]
doAssert a * b == @[3, 10, 8]
doAssert a.eval(3) == 7
type Mint = modint998244353
let f: poly[Mint] = @[Mint(2), Mint(6)]
doAssert f.integral() == @[Mint(0), Mint(2), Mint(3)]

```

係数は昇冪順。加減算は足りない係数を零で伸ばし、末尾零を自動では除きません。積は両入力が非空なら長さn+m-1のseqを返します。**空入力の積は正規化されておらず、呼出側で零多項式を判定してください。** 両方空なら負の確保長になる経路があります。

加減乗算に必要なのはT(0)と対応する係数演算です。積分には`T / int`がTへ返る演算が必要で、通常のint多項式にNimの浮動小数点除算を暗黙適用するAPIではありません。標準floatだけでもfloat/intは一致しないため、積分の例は対応演算を持つModintを使います。Modintなら必要な分母が可逆であることを確認します。積分定数は0、空の評価はT(0)です。

加減算O(max(n,m))、積O(nm)、scalar積/評価/積分O(n)。領域は結果長に比例します。大次数やinv/log/expが必要なら[formal_power_series](formal_power_series.html)。同じseq表現のoperatorを複数importする場合は、overloadの選択に注意してください。別用途・係数契約のため無理に統合していません。
