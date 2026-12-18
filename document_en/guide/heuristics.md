# Heuristic search and independent candidates

## Choose by task

| Task | Library | Conditions |
|---|---|---|
| Hill climbing and annealing | A Nim loop with search primitives | Keep the state, scoring and neighborhood in the loop. |
| Randomness | `std/random` | Fix random-consumption order as well as the seed. |

## Preconditions and tradeoffs

The first series provides a cooperative budget, sampling, temperature functions, and acceptance. The caller owns the loop and state. Compare integer best scores in the original type and choose the optimization direction explicitly. Save an independent best state and make every undo restore all changed fields and caches.

## Examples and detailed contracts

Follow the references above for minimal examples, type parameters and complexity.

[Library index](../index.html)

## Two neighborhoods with delta scoring

The first example scores a swap by its delta and applies accepted proposals. Each branch passes an existing weight table directly. The second example applies the swap before the decision and undoes rejected moves. It retains the best state as a value; the first example takes an independent sequence snapshot. The example inputs bound the score arithmetic.

[Search budget](../extra/heuristic/budget.html) · [Random sampling and weighted choice](../extra/heuristic/sampling.html) · [Temperature schedules](../extra/heuristic/temperature.html) · [Move acceptance](../extra/heuristic/acceptance.html)

~~~nim
import std/[os, random]
import atcoder/extra/heuristic/[acceptance, budget, temperature, sampling]

const cost = [[12,4,10,8],[7,8,5,11],[9,6,11,3],[8,10,4,9]]
const offset = 9_007_199_254_740_992'i64
# Each term is in 0..12, each proposal subtracts two terms and adds two.
# The exact objective is in offset..offset+48, safely inside int64.
static:
  for row in cost:
    for term in row: doAssert term in 0..12
  doAssert offset <= high(int64) - 48

proc snapshot(order: seq[int]): seq[int] =
  result = newSeq[int](order.len)
  for i, job in order: result[i] = job

proc score(order: seq[int]): int64 =
  result = offset
  for i, job in order: result += int64(cost[i][job])

var rng = initRand(42)
var budgetState = if paramCount() == 0: initIterationBudget(1024)
                  else: initTimeBudget(100, reserveMs=10, checkEvery=32)
let early = prepareWeights([3.0, 1.0])
let late = prepareWeights([1.0, 3.0])
var current = @[0,1,2,3]
var best = snapshot(current)
var currentScore = score(current)
var bestScore = currentScore
while budgetState.nextStep():
  let progress = budgetState.progress
  let neighborhood =
    if progress < 0.6: chooseWeighted(rng, early)
    else: chooseWeighted(rng, late)
  let i = rng.rand(current.high)
  let j = if neighborhood == 0: rng.rand(current.high)
          else: (i + 1) mod current.len
  if i == j: continue
  let removedCost = int64(cost[i][current[i]]) + int64(cost[j][current[j]])
  let addedCost = int64(cost[i][current[j]]) + int64(cost[j][current[i]])
  let after = currentScore + (addedCost - removedCost)
  let t = geometricTemperature(5.0, 0.1, progress)
  if acceptsTransition(currentScore, after, minimize, t, rng):
    swap(current[i],current[j])
    currentScore = after
    if after < bestScore:
      best = snapshot(current)
      bestScore = after
doAssert score(best) == bestScore
doAssert score(current) == currentScore
echo bestScore - offset, " ", best
~~~

## Rollback after applying a rejected proposal

~~~nim
## Apply a proposal in place, then undo it on rejection.
import std/[algorithm, random]
import atcoder/extra/heuristic/[acceptance, budget, sampling, temperature]

const cost = [[12, 4, 10, 8], [7, 8, 5, 11], [9, 6, 11, 3], [8, 10, 4, 9]]
type Assignment = array[cost.len, int]

proc score(state: Assignment): int =
  for i, job in state:
    result += cost[i][job]

var rng = initRand(42)
var searchBudget = initIterationBudget(1_024)
let weights = prepareWeights([3.0, 1.0])
var current: Assignment = [0, 1, 2, 3]
var best = current
var currentScore = score(current)
var bestScore = currentScore
var rejected = 0

while searchBudget.nextStep():
  let i = rng.rand(current.high)
  let j =
    if chooseWeighted(rng, weights) == 0: rng.rand(current.high)
    else: (i + 1) mod current.len
  if i == j: continue

  # Only the two assigned rows change. The score of any assignment is 0..48.
  let oldTerms = cost[i][current[i]] + cost[j][current[j]]
  let newTerms = cost[i][current[j]] + cost[j][current[i]]
  let proposedScore = currentScore + (newTerms - oldTerms)
  swap(current[i], current[j])
  let temp = geometricTemperature(5.0, 0.1, searchBudget.progress)
  if acceptsTransition(currentScore, proposedScore, minimize, temp, rng):
    currentScore = proposedScore
    if currentScore < bestScore:
      best = current
      bestScore = currentScore
  else:
    swap(current[i], current[j])
    inc rejected

  when not defined(release):
    doAssert score(current) == currentScore

# The fixed-seed example visits both outcomes. Use exhaustive search as a
# small independent check of the retained best assignment.
var permutation: Assignment = [0, 1, 2, 3]
var exact = int.high
while true:
  exact = min(exact, score(permutation))
  if not nextPermutation(permutation): break
doAssert rejected > 0 and bestScore == score(best) and bestScore == exact
echo bestScore, " ", best
~~~

Correctness was checked with fixed seeds and iteration counts. The timed path received a smoke test. Search quality under a time limit and formal performance remain unmeasured. Runners, statistics, beam search and Zobrist hashing have separate review tracks.

## Comparing local scoring on a binary path

The [complete binary-path program](https://github.com/Nim-ACL/Nim-ACL/blob/master/examples/heuristic/binary_path_annealing.nim) chooses one bit per position. It pays a penalty for disagreeing with a preferred bit and a boundary penalty when neighbors differ. It proposes flips of one bit or two adjacent bits and keeps a separate best solution.

The first input line contains the size, step count, seed and mode. The remaining lines contain the preferred bits, one disagreement weight per bit, and one boundary weight per adjacent pair. It writes the best cost and bit string to stdout and the search duration in nanoseconds to stderr.

```text
4 600 7 delta
0101
6 6 6 6
1 1 1
```

- `rescore` applies a move, scores the entire path in O(n), and undoes a rejection.
- `delta` calculates the new score before mutating. Only the changed positions and the two outer edges matter. An internal edge between two flipped bits retains its cost.
- `rollback` measures those same local terms before and after a move. Its rollback is the same flip again. If edits stop being self-inverse, record the information needed to undo them.

All three modes matched the best score and bit string for each paired seed in the local trial. For length 1,024 and 18,000 iterations on an Apple M2, full rescoring took about 2.14–2.30 µs/iteration across the three seed medians. The two local modes took about 0.079–0.083 µs/iteration. The neighborhood, seed, temperature schedule and step count were held fixed. This is a local comparison on a teaching problem. Equal-time solution quality and AtCoder judge performance remain unmeasured. For this path, a two-state dynamic program can compute the exact optimum, useful as a check on search quality.

[AtCoder's introductory heuristic editorial](https://img.atcoder.jp/intro-heuristics/editorial.pdf) · [Library index](../index.html)

## Beam state ownership

For Beam, begin with complete state copies while states are small. For large states with short edit descriptions, parent IDs plus recorded edits can reduce copying, at the cost of restoration and keeping ancestors alive. Reversible edits let a traversal reuse a mutable state when undo restores it exactly. Rank ties deterministically and keep hash collisions distinct by verifying the state before dropping a candidate. Width, evaluation quality and duplicate handling all affect the search. [Rafbill's AHC021 editorial](https://atcoder.jp/contests/ahc021/editorial/6681)
