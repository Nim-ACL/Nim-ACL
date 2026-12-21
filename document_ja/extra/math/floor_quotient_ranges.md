# 床商の最大区間列挙

`floorQuotientRanges(n)` は `n div d` が等しい最大区間を、分母の小さい順に `(first, last, quotient)` として列挙します。両端を含み、分母 `1..n` を一度ずつ覆います。入力は非負整数です。0では何も列挙しません。各フィールドの型は入力と同じです。

先頭で得た商を `q` とすると、`n div q` がその区間の最後の分母です。区間数は O(√n)、補助領域は O(1) です。区間から積や和を求める場合は、呼び出し側で結果が収まる型を選んでください。

```nim
import atcoder/extra/math/floor_quotient_ranges

var total = 0'u64
for (first, last, q) in floorQuotientRanges(10'u64):
  total += (last - first + 1) * q
doAssert total == 27
```
