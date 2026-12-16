# 状態のZobristキー

| API | 引数、戻り値、計算量 |
| --- | --- |
| `initZobristTable(domains, rng)` | 各位置の正の値域サイズと可変の乱数生成器。時間・空間 O(sum(domains)) でキー表を返し、その個数だけ乱数を消費する。 |
| `len(table)`、`table[position, value]` | 位置の個数または uint64 のキー1個。O(1)。 |
| `hashState(table, values)` | 各位置のキーのXOR。O(位置数)。 |
| `updateHash(table, hash, position, oldValue, newValue)` | 渡したハッシュをO(1)で更新する。新旧の値を入れ替えると元に戻る。 |

添字、値、値域、長さの条件違反では `ValueError`。キー表はキーを所有し、呼出し側は状態・ハッシュ・乱数生成器を管理する。差分更新中にキーの確保は発生せず、表や状態を変更しない。衝突する可能性があるため、厳密な同値判定では状態全体を比較する。完全例は `examples/heuristic/zobrist_rollback.nim`。時間制限下の探索品質は未評価。

掲載例はリポジトリの実装を使います。正式性能は未測定です。

~~~nim
import std/random
import atcoder/extra/heuristic/zobrist
var rng = initRand(17)
let table = initZobristTable([2, 2], rng)
let original = table.hashState([0, 1])
var key = original
table.updateHash(key, 0, 0, 1)
doAssert key == table.hashState([1, 1])
table.updateHash(key, 0, 1, 0)
doAssert key == original
~~~
