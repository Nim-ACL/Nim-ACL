# 添字tupleによる入れ子配列の操作

公開版では値だけを並べた添字リテラルを使います。名前付き添字や評価回数の保証は、v0.5.3の例として扱いません。代入の安全な既存表記は `a[i][j] = value` です。深さdに対して標準添字演算をd回行います。

## 最小実行例

```nim
import atcoder/extra/other/tuple_indexing
var a = @[@[1, 2], @[3, 4]]
doAssert a[(0, 1)] == 2
a[1][0] = 9
doAssert a[(1, 0)] == 9
```
