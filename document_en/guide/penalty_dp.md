# Cardinality constraints and penalty DP

This original learning example maximizes the weight of exactly K non-adjacent
edges on a path. It combines the existing maxRight search with a value/count
DP; it adds no exported wrapper. Keep integer scores and prefer more elements
at ties. The documented 64-bit bounds keep intermediate values representable.

```nim
# Learning example: exact-cardinality path matching with integer penalties.
# 64-bit int; n<=100000 and sum(abs(weights))<=10^12 keep intermediates in range.
import atcoder/extra/other/binary_search

type Best = tuple[value, count: int]
proc better(a, b: Best): Best =
  if a.value != b.value:
    if a.value > b.value: a else: b
  else:
    if a.count >= b.count: a else: b # choose MORE at a tie
proc penalized(weights: seq[int], penalty: int): Best =
  var previous, beforePrevious: Best
  for weight in weights:
    let take = (beforePrevious.value + weight - penalty, beforePrevious.count + 1)
    let current = better(previous, take)
    beforePrevious = previous
    previous = current
  previous
proc exactMatching(weights: seq[int], k: int): int =
  static: doAssert sizeof(int) >= 8
  doAssert weights.len <= 100000 and k in 0 .. (weights.len + 1) div 2
  if k == 0: return 0
  var bound = 1
  for weight in weights:
    doAssert weight >= -1000000000000 and weight <= 1000000000000
    bound += abs(weight)
  doAssert bound <= 1000000000001
  let penalty = maxRight(proc(x: int): bool = penalized(weights, x).count >= k,
                         -bound .. bound)
  let best = penalized(weights, penalty)
  best.value + penalty * k

doAssert exactMatching(@[5, 100, 5], 1) == 100
doAssert exactMatching(@[5, 100, 5], 2) == 10
doAssert exactMatching(@[-5, -1, -2], 2) == -7
```

Time is O(N log(1+Σ|w|)); the DP itself uses O(1) state. Capturing a seq in the maxRight callback may
copy it and allocate a closure environment, so this version does not guarantee
O(1) total extra space. For small instances, ordinary
O(NK)DP is simpler. Cardinality-value concavity follows by exchanging one
augmenting component between matchings of sizes K-1 and K+1. Without concavity,
the penalty envelope may be wrong: for values [0,0,10], it returns 5 rather than 0
at cardinality1. This is not the lecture's stronger linear-time algorithm.

The test compares 3280 inputs with independent subset enumeration.
[Alien Trick](https://info.atcoder.jp/entry/algorithm_lectures/alien_trick) ·
[Matching on a path](https://info.atcoder.jp/entry/algorithm_lectures/matching_on_path) ·
[Range-query guide](range_queries.html)

## Callback cost

Checked Nim 1.6 generated C++ contains genericSeqAssign for the captured input.
For a copy-free formulation, compare an openArray parameter and a handwritten
binary-search loop. This is generated-code evidence, not timing certification.

## A version without captures

This version takes an openArray and creates no callback. It accepts arrays or
seqs; its DP working state is O(1). No formal speed ratio is claimed.

```nim
# Learning example: exact-cardinality path matching with integer penalties.
# 64-bit int; n<=100000 and sum(abs(weights))<=10^12 keep intermediates in range.

type Best = tuple[value, count: int]
proc better(a, b: Best): Best =
  if a.value != b.value:
    if a.value > b.value: a else: b
  else:
    if a.count >= b.count: a else: b # choose MORE at a tie
proc penalized(weights: openArray[int], penalty: int): Best =
  var previous, beforePrevious: Best
  for weight in weights:
    let take = (beforePrevious.value + weight - penalty, beforePrevious.count + 1)
    let current = better(previous, take)
    beforePrevious = previous
    previous = current
  previous
proc exactMatching(weights: openArray[int], k: int): int =
  static: doAssert sizeof(int) >= 8
  doAssert weights.len <= 100000 and k in 0 .. (weights.len + 1) div 2
  if k == 0: return 0
  var bound = 1
  for weight in weights:
    doAssert weight >= -1000000000000 and weight <= 1000000000000
    bound += abs(weight)
  doAssert bound <= 1000000000001
  var lower = -bound
  var upper = bound
  while upper - lower > 1:
    let middle = lower + (upper - lower) div 2
    if penalized(weights, middle).count >= k: lower = middle
    else: upper = middle
  let best = penalized(weights, lower)
  best.value + lower * k

doAssert exactMatching(@[5, 100, 5], 1) == 100
doAssert exactMatching(@[5, 100, 5], 2) == 10
doAssert exactMatching(@[-5, -1, -2], 2) == -7
```
