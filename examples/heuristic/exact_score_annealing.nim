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
