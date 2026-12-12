# Itertools: choosing an enumeration API

Import `atcoder/extra/other/itertools` for lazy permutations, combinations and products.
These APIs are also available through `chaemon_header`; all existing names remain supported.

| Task | API / idiom | Contract |
|---|---|---|
| Full / partial permutations | `permutations(pool)` / `permutations(pool, r)` | Distinct **positions**, no ordering comparison required |
| Choose r positions | `combinations(pool, r)` | Increasing input indices |
| Repeat the same choices k times | `product(pool, k)` / `cartesianPower(pool, k)` | Rightmost coordinate changes fastest |
| Power of an ordinal range | `(lo .. hi) ^ k` | Materializes the whole range on construction; avoid huge ranges |
| Different choices per coordinate | `cartesianProduct(pools)` | `openArray[seq[T]]`; emits one row at a time |
| Subsets of a bitmask | `subsets(mask)` | Includes zero; counts through ascending set-bit positions |
| Subsets of bit positions | `subsets(positions)` | **Distinct positions in [0, bit width)**; counts in the supplied position order |
| Distinct value permutations | Sort, then `std/algorithm.nextPermutation` | Requires comparisons; process the initial empty row too |
| Adjacent pairs | Index loop `1 ..< a.len` | No intermediate seq |
| Prefix accumulation | Update a variable in a loop, or use existing `CumulativeSum` | `sequtils.foldl` computes one aggregate, not all prefixes |
| Consecutive equal runs | `runLengthEncode(a)` from `extra/algorithm/run_length_encoding` | Values and lengths, not Python groupby subiterators |

No aliases for pairwise, accumulate or groupBy are added. Combinations with replacement remain a separate possible extension.
`combinations([1,1,2], 2)` emits `[1,1], [1,2], [1,2]`.
`permutations([1,1,2])` emits six rows; sorted nextPermutation emits three distinct value rows.
Duplicate bit positions such as `subsets(@[1,1])` form a known unresolved contract and can loop forever.
Normalization/rejection has not been adopted. Use an integer mask or distinct positions.

## Examples

<!-- ITERTOOLS_EXAMPLES -->
```nim
import atcoder/extra/other/itertools
var count = 0
for route in permutations([1, 2, 3]):
  doAssert route.len == 3
  count.inc
doAssert count == 6
```

```nim
import atcoder/extra/other/itertools
var total = 0
for pair in combinations([10, 20, 30], 2):
  total += pair[0] + pair[1]
doAssert total == 120
```

```nim
import atcoder/extra/other/itertools
var count = 0
for switches in (0 .. 1) ^ 3:
  doAssert switches.len == 3
  count.inc
doAssert count == 8
var choices: seq[seq[string]]
for choice in cartesianProduct([@["A", "B"], @["X"]]):
  choices.add(choice)
doAssert choices == @[@["A", "X"], @["B", "X"]]
```

```nim
import atcoder/extra/bit/bitmask
var masks: seq[int]
for mask in subsets(0b101): masks.add(mask)
doAssert masks == @[0, 1, 4, 5]
```

```nim
import std/algorithm
var word = @['a', 'a', 'b']
var count = 0
while true:
  count.inc
  if not word.nextPermutation: break
doAssert count == 3
let values = [2, 3, 4]
var adjacentSum = 0
for i in 1 ..< values.len:
  adjacentSum += values[i - 1] * values[i]
doAssert adjacentSum == 18
```

<!-- ITERTOOLS_EXAMPLES -->

## Boundaries and ownership

- r=0, repeat=0, and a product of zero pools each emit one empty row.
- Negative r/repeat, or r>pool.len, emit no rows. Python raises for negative arguments.
- An empty pool with positive repeat emits nothing, but currently allocates repeat pool slots; avoid huge repeat values.
- Ordinal ranges include their endpoint. To avoid the v0.5.3 defect for ranges ending at `int.high`, use `product([int.high - 1, int.high], 1)` for a small pool.
- Each yielded seq can be retained and changed independently. Elements use normal Nim assignment;
  reference payloads still refer to the same objects. There is no deep copy of ref objects.
- product snapshots the pool when iteration starts; CartesianPower snapshots on construction.
  Do not mutate source pools during permutations, combinations or cartesianProduct iteration.
- break stops enumeration without constructing remaining results. CartesianPower can be iterated again.
- Give empty inputs an element type when needed: `let empty: seq[int] = @[]`.

## Complexity

Let n be pool length, r the selection length, and d the number of coordinates.
Bounds include constructing each result row and assume constant-time element assignment.

| API | Setup | Worst transition / row | Auxiliary space, excluding collected results |
|---|---:|---:|---:|
| permutations | O(n+r) | O(n+r), including index rotation | O(n+r) |
| combinations | O(r) | O(r) | O(r) |
| product | O(nd+n+d) | O(d) | O(nd+n+d) |
| cartesianProduct | O(d) | O(d) | O(d) |
| cartesianPower construction | O(n) | iteration uses product | O(n) |
| subsets(mask) | O(bit width) | O(number of set bits) | O(number of set bits) |

Current product setup is O(n) for zero repeat and O(d) for a positive repeat with an empty pool.
CartesianPower saves the entire pool even for nonpositive repeat. Proposed optimizations did not meet the fixed performance gates and are not adopted.
Counts are n!/(n-r)!, C(n,r), and n^d. No total count is computed in a machine int.
A single row and the saved pool must still fit in memory.
`std/algorithm.product(pools)` eagerly returns all rows and has a different signature.
Legacy `algorithmutils.permutation` and `combination` remain compatibility entry points.
Seq assignment can copy contents in Nim; product may copy n elements into each of its d internal pools, so the table gives that upper bound.

Slice-based ordinal iterators stop after the inclusive endpoint, including when it is the maximum value of the type.
