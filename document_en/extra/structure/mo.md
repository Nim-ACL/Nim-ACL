# Mo (legacy constructor)

Answer interval queries offline by moving both endpoints of a maintained range.

## Minimal example

```nim
import atcoder/extra/structure/mo
var queries: Mo = initMo(5, Q = 2)
queries.insert(0, 3)
queries.insert(1, 5)
var total = 0
var answers = newSeq[int](2)
proc includeIndex(i: int) = total += i + 1
proc excludeIndex(i: int) = total -= i + 1
proc save(id: int) = answers[id] = total
queries.run(includeIndex, includeIndex, excludeIndex, excludeIndex, save)
doAssert answers == @[6, 14]
```

## Recommended API and migration

Import `atcoder/extra/structure/mo` for the existing constructor. `initMo(N,Q)` takes the **expected number of queries** as its second argument. Insert exactly Q half-open intervals with `insert(l,r)`, or construct from equal-length sequences using `initMo(N,lefts,rights)`.

Pass callbacks in the order `run(addLeft,addRight,deleteLeft,deleteRight,save)`. Movement callbacks receive the affected element index. `save(id)` stores the current answer using the insertion-order query id; execution order differs from input order. Left/right callbacks may differ for order-sensitive states. Initialize the maintained state for an empty interval before each run.

New code should usually choose [algorithm/mo](../algorithm/mo.html), whose second argument is **blockSize**, not Q. Both entries share the existing internal core rather than duplicate sorting/traversal algorithms. When importing both, qualify constructors or name `Q=...` / `blockSize=...`; infer the returned state type instead of assuming an import-order-dependent Mo alias.

## Contracts and cost

Require N,Q>=0 and `0 <= l <= r <= N`. Queries must all be known before run. The legacy block width depends on N and Q, with at least one element per block. Even blocks visit decreasing right endpoints and odd blocks increasing right endpoints, preserving the established ordering policy.

For block width B, sorting takes O(Q log(Q+1)), and endpoint movement takes O(QB + N²/B) callback invocations, plus O(Q) result callbacks. Multiply by the cost of each callback. Stored queries use O(Q) space; the application maintains its own aggregates.

The example uses unique callback names because Nim 1.6.20 can leave an overloaded `add` unresolved against system.add when passed as an unconstrained generic argument. No new library alias is needed. The corrected example runs on Nim 1.6.20, 2.2.4 and 2.2.10.

## Choosing another approach

Use prefix sums for static sums, a Fenwick/segment tree when updates and queries must be processed online, and Mo when interval answers can be updated by cheap insertions/deletions but have no convenient associative fold. [Choosing range-query structures](../../guide/range_queries.html) covers the tradeoffs.

The repository has current/legacy Mo and compatibility regressions. Local callback examples do not certify every problem-specific add/remove implementation.
