# 戻り値の種類を選ぶenum

`ReturnType`は`Length=0`、`Index=1`、`Value=2`、`IndexAndValue=3`のenumです。列挙や探索のAPIが、長さ・添字・値・添字と値のどれを返すか指定するために使います。

このmoduleだけで探索や戻り値の変換を実行するわけではありません。受け手のAPIがその指定に対応する必要があります。各enum値の意味は使用先の契約を確認してください。宣言だけなので構築・比較はO(1)、追加のcontainerやcallbackはありません。

## 最小例

```nim
import atcoder/extra/other/return_type
let kind = ReturnType.IndexAndValue
doAssert ord(kind) == 3
doAssert ReturnType.Length != ReturnType.Value
```
