# 整数平方根

`sqrt_int(s)`は非負のintに対して⌊√s⌋を返します。実数に変換せず、bit幅から初期値を決めた整数Newton法を使います。0と1も利用できます。負数は平方根の契約外で、例外を検査して返すAPIではありません（現実装はs≤1をそのまま返します）。

固定長整数の除算を単位コストとすればO(log log(s+2))回の更新、O(1)領域です。極値の答えを検査するときは、`(r+1)*(r+1)`がoverflowし得るので、例のように商で比較できます。実数近似なら標準sqrt、完全平方数の判定ならこの結果を使って表現可能なr*rとsを比較します。

## 最小例

```nim
import atcoder/extra/math/sqrt_int
doAssert sqrt_int(0) == 0
doAssert sqrt_int(15) == 3
doAssert sqrt_int(16) == 4
let r = sqrt_int(int.high)
doAssert r <= int.high div r
doAssert r + 1 > int.high div (r + 1)
```
