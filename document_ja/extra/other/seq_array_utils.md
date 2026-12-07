# seq_array_utils

> v0.5.3で利用できる既存インターフェースを使ってください。索引の非収録項目は利用できません。

従来の`Seq`、`Array`と別記法を提供する。既存コードの構文・動作は維持する。

<!-- nim-test: legacy -->
```nim
import atcoder/extra/other/seq_array_utils
let empty = Seq[int]
let defaults = Seq[2, 3: int]
var initialized = Seq[2, 3: 7]
initialized[0][0] = 9
doAssert empty.len == 0
doAssert defaults[1][2] == 0
doAssert initialized[1][0] == 7
doAssert ([2, 3] @ 0) == defaults
var fixed = Array[2, 3: 0]
doAssert fixed[1][2] == 0
```

`Seq[T]`は空のseq、`Seq[n: T]`は型のデフォルト値、`Seq[n, m: expression]`は多次元生成を表す。
初期値式は各要素で評価する。内側の寸法式は行ごとに評価することがある。
`Array`と`@@`は固定長配列用であり、寸法はその型の制約に従う。
既存ref変数を渡した場合の共有は、通常のNimと同じである。

新APIは各寸法を一度ずつ評価するため、副作用を持つ寸法を移行するときは評価回数を確認する。
一次元なら標準`newSeq`／`newSeqWith`も利用できる。
