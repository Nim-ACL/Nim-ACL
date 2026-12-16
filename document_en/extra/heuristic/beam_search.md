# Beam selection

| API | Arguments and return |
| --- | --- |
| `selectBeam(candidates, width, better)` | Read-only candidate array, maximum size, and a strict weak ordering predicate. Returns a new sequence in best-first order. |
| `selectBeamUnique(candidates, width, key, better)` | Also accepts a key function. Returns at most one candidate for each equal key. |

Negative width raises `ValueError`. Zero width and empty input skip callbacks. Nonempty selection requires non-nil callbacks. Ties keep input order. For duplicate keys, the best candidate survives, with the earliest best input winning a tie. The output order uses the surviving candidates' positions. Hash collisions are resolved by key equality. Include all state needed for future expansion and keep keys stable while selecting.

Sorting takes O(N log N) comparisons and O(N) temporary entries. Deduplication adds an expected O(N) hash scan and stores up to min(width, N) keys. Collisions can make the scan quadratic. Copy and callback costs depend on the supplied types. The caller owns state and any parent-ID arena. Reference payloads can remain shared in the result. See `examples/heuristic/beam_grid.nim` for a full search. Time-limited search quality has not been evaluated.

The examples use the repository implementation. Formal performance has not been measured.

~~~nim
import atcoder/extra/heuristic/beam_search
let selected = selectBeam([3, 1, 2], 2, proc(a, b: int): bool = a < b)
doAssert selected == @[1, 2]
~~~
