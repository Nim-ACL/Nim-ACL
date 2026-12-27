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

## Choose neighborhoods and store only the Beam states you need

Start from a feasible greedy solution and an objective that can be independently recalculated. Check a small deterministic example first. Compare local improvements, then use delta evaluation and annealing to move across worse intermediate states. Keep a separate best state. When testing temperature schedules and restart policies, reserve inputs or seeds for the final comparison. Compare quality with the same elapsed budget and report score distributions as well as iterations and accepted moves.

In the binary-path example, flipping an interval changes its unary terms and only the edges at its endpoints. Internal edge costs are unchanged. The delta therefore costs O(interval length). Strong boundary costs can prevent a single-bit flip even when several adjacent flips together improve the state. A mixture with interval flips tries those joint moves. A smooth input may need only one- and two-bit flips.

| 40 ms, five seeds | Single flip | One/two bits | Mix with intervals | Interval-heavy early |
|---|---:|---:|---:|---:|
| Smooth | 1529 | 1526 | 1527 | 1526 |
| Strong boundaries | 3532 | 3329 | 3106 | 3118 |
| Blocks | 1516 | 1245 | 1072 | 1081 |

These are M2 median costs, lower is better. The independent exact DP gives 1526, 3103 and 1072. On the strong-boundary input, the interval mix completed fewer attempts (478,133 vs 604,293), yet improved the score. The interval width and weights are example parameters, not defaults. In a previous time sweep on a different input, the strong-boundary median went from 4032 at 10 ms to 3567 at 300 ms; the 100 ms value was 3569. The separate restart experiment had a 100 ms single-run median of 3583. Raising the budget eventually helped less, and restart helped on some settings but hurt that strong-boundary example.

For Beam, separate the complete state from a light record containing the parent's index, the operation, the score and optional hash. While the previous layer is immutable, compute records from it, rank them, and copy or construct the complete state only for survivors. Keep an explicit tie-break order. Build or restore a path using saved operations and stable identifiers. A hash is a fast filter; exact deduplication requires comparing the relevant state. If scoring needs a complete state or operations are expensive to replay, the savings may be smaller.

```text
old layer -> (parent, operation, score, hash) -> select survivors -> materialize
                         |
                         +-> optional equality check for matching hashes
```

At the previous fixed width of 128 and depth 512, survivors-only took 10.21 ms versus 15.29 ms for copying every candidate and 49.77 ms for replaying every parent from the root. The paths and costs agreed. In a new 10 ms layer-boundary experiment, a calibrated width of 192 worked for both strategies with 256 B states. With 4096 B states, copying all candidates supported width 24 and survivors-only supported width 96 on the tested calibration grid. All held-out runs completed 256 layers and median cost was 994 in both cases. The wider beam processed more candidates without improving this example's median score. The budget is checked between layers, and the example greedily completes the remaining suffix if the deadline is reached.

The complete standalone examples are examples/heuristic/neighborhood_design.nim and examples/heuristic/beam_budget_paths.nim. The second uses the existing Beam and Zobrist modules; it keeps exact scoring and reconstruction within the problem-specific program. An Euler tour can avoid rebuilding every parent in problems where updates are reversible. A cheap approximate score followed by a tighter final evaluation can be useful when complete scoring is expensive. [AHC021 editorial](https://atcoder.jp/contests/ahc021/editorial/6681?lang=ja) · [AHC043 editorial](https://atcoder.jp/contests/ahc043/editorial/12355)

### Read the speed and quality comparisons separately

An M2 iteration-cost probe at length 1,024 measured about 2.14–2.30 µs for full scoring and 0.079–0.083 µs for local scoring (about 27–29×). A separate 30 ms experiment at that length had median cost 2,636 for full scoring, 2,554 for delta, and 2,554.5 for rollback. Iteration throughput is a different measurement from solution quality.

The 40 ms neighborhood experiment improved one strong-boundary input from 3,532 to 3,106, about 12.06% lower cost. That experiment uses its own input and seed set. The 10 ms Beam experiment with 4 KiB states supported four times the width while the median cost stayed at 994. Choose smaller snapshots, deferred materialization or path replay according to which work is expensive in the problem. These observations come from specific workloads and do not combine into an overall speed or quality factor.


[Annealing scores](../extra/heuristic/annealing.html) · [Delta and rollback validation](../extra/debug/annealing_check.html) · [Search history](../extra/debug/annealing_trace.html)

## Offline comparison and parameter search

Run `python3 tools/ahc/tune.py batch experiment.json output-batch` for paired cases and seeds, or `python3 tools/ahc/tune.py run experiment.json output-tuning` for a bounded grid search. Use an external scorer and separate training, selection and holdout cases. Configuration and examples are in the repository at `tools/ahc/README.md`.

[Neighborhood profiling](../extra/debug/annealing_profile.html) records stage-specific acceptance, gains and explicit timing samples. [Experiment parameters](../extra/heuristic/experiment_parameters.html) can be added to handwritten solvers. The ordinary build removes observation and environment lookup.

Source `tools/ahc/ahc_preview.vim` in a trial session to use free `,b` and `,p` mappings with a source-sidecar `.ahc.json`. Stop or resume a background job with `:NaclAhcStop` or `:NaclAhcResume`. Existing `,s` and `,d` remain available.
