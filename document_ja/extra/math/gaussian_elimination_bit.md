# GF(2)のbit基底

bit列をGF(2)上の行ベクトルとして扱い、xorで掃き出します。通常の整数やModintの加減除算によるGaussian eliminationとは別の処理です。

`base(a,n)`はbit位置0..<nを下位から処理し、`(base,pivot,rest)`を返します。base[i]のpivot[i]は1で、他の基底行の同じpivot bitは0です。restは処理範囲内のbitがすべて0になった残りの行で、範囲外のbitまで0とは限りません。要求範囲でのrankはbase.lenです。

Tにはbitの`[]`とxor、通常の値のコピーが必要です。整数には例のbitutilsを明示的にimportします。0≤n≤使用するbit幅とし、可変長bitsetなら各行にその幅が必要です。ref要素の深いcloneを行うAPIではありません。

行数m・対象bit数nに対しO(mn)回のbit検査/xor、O(m)個のTの作業領域です。大きなbitsetのxor自体のword数も費用に含めます。返り値は基底情報であり、解の存在判定や全解のparameter化を自動で行う連立方程式APIではありません。

## 最小例

```nim
import atcoder/extra/other/bitutils
import atcoder/extra/math/gaussian_elimination_bit
let answer = base(@[3'u64, 5'u64, 6'u64], 3)
doAssert answer.base.len == 2
doAssert answer.pivot == @[0, 1]
doAssert answer.rest == @[0'u64]
for i, row in answer.base:
  for j, p in answer.pivot:
    doAssert row[p] == (if i == j: 1 else: 0)
```
