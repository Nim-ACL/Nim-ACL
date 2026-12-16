# Zobrist state keys

| API | Arguments, return, cost |
| --- | --- |
| `initZobristTable(domains, rng)` | Positive domain size for each position and a mutable random generator. Returns an owned key table in O(sum(domains)) time and space and advances rng that many times. |
| `len(table)`, `table[position, value]` | Position count or one uint64 key in O(1). |
| `hashState(table, values)` | XOR of one key per position in O(number of positions). |
| `updateHash(table, hash, position, oldValue, newValue)` | Mutates the supplied hash in O(1). Exchange old and new values to roll it back. |

An invalid index, value, domain or length raises `ValueError`. The table owns its keys. The caller owns the state, hash and generator. Updating a hash allocates no keys and changes neither the table nor the state. A collision is possible. Compare full states when equality matters. See `examples/heuristic/zobrist_rollback.nim`. Time-limited search quality has not been evaluated.

The examples use the repository implementation. Formal performance has not been measured.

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
