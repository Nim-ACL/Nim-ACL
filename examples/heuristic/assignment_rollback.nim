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
