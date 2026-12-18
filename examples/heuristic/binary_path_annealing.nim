import std/[random, strutils, times, monotimes]
import atcoder/extra/heuristic/[acceptance, budget, sampling, temperature]

type
  Problem = object
    preferred: string
    mismatch, boundary: seq[int64]
  SearchMode = enum rescore, delta, rollback

proc site(problem: Problem, state: openArray[bool], i: int): int64 =
  if state[i] != (problem.preferred[i] == '1'): problem.mismatch[i] else: 0

proc edge(problem: Problem, state: openArray[bool], i: int): int64 =
  if i >= 0 and i + 1 < state.len and state[i] != state[i+1]:
    problem.boundary[i]
  else:
    0

proc total(problem: Problem, state: openArray[bool]): int64 =
  for i in 0..<state.len:
    result += problem.site(state,i) + problem.edge(state,i)

proc editedCost(problem: Problem, state: openArray[bool], first,last: int): int64 =
  # Flipping a contiguous interval leaves its internal edges unchanged.
  for i in first..last: result += problem.site(state,i)
  result += problem.edge(state,first-1) + problem.edge(state,last)

proc flip(state: var seq[bool], first,last: int) =
  for i in first..last: state[i] = not state[i]

proc solve(problem: Problem, iterations: int, seed: int64, mode: SearchMode):
    tuple[cost: int64, state: seq[bool]] =
  var rng = initRand(seed)
  var state = newSeq[bool](problem.preferred.len)
  var current = problem.total(state)
  result.cost = current
  result.state = newSeq[bool](state.len)
  var budget = initIterationBudget(iterations)
  let weights = prepareWeights([3.0,1.0])

  while budget.nextStep():
    let span = 1 + rng.chooseWeighted(weights)
    let first = rng.rand(state.len - span)
    let last = first + span - 1
    let temperature = geometricTemperature(20.0,0.25,budget.progress())
    var proposed: int64
    case mode
    of rescore:
      state.flip(first,last)
      proposed = problem.total(state)
    of delta:
      let before = problem.editedCost(state,first,last)
      for i in first..last:
        let old = problem.site(state,i)
        proposed += problem.mismatch[i] - old
      for i in [first-1,last]:
        if i >= 0 and i + 1 < state.len:
          proposed += problem.boundary[i] - problem.edge(state,i)
      proposed += current - before
    of rollback:
      let before = problem.editedCost(state,first,last)
      state.flip(first,last)
      proposed = current - before + problem.editedCost(state,first,last)

    let accepted = acceptsTransition(current,proposed,minimize,temperature,rng)
    if accepted:
      if mode == delta: state.flip(first,last)
      current = proposed
      if current < result.cost:
        result.cost = current
        for i in 0..<state.len: result.state[i] = state[i]
    elif mode != delta:
      state.flip(first,last)

  doAssert result.cost == problem.total(result.state)

proc readWeights(line: string, size: int): seq[int64] =
  for word in line.splitWhitespace():
    let number = parseBiggestInt(word)
    doAssert number in 0..1_000_000
    result.add number
  doAssert result.len == size

let header = stdin.readLine().splitWhitespace()
doAssert header.len == 4
let n = header[0].parseInt()
let steps = header[1].parseInt()
let seed = header[2].parseBiggestInt()
let mode = parseEnum[SearchMode](header[3])
doAssert n in 2..1_000_000 and steps > 0
let preferred = stdin.readLine()
doAssert preferred.len == n
for bit in preferred: doAssert bit in {'0','1'}
let problem = Problem(preferred: preferred, mismatch: readWeights(stdin.readLine(),n),
                      boundary: readWeights(stdin.readLine(),n-1))
let started = getMonoTime()
let best = problem.solve(steps,seed,mode)
let elapsed = (getMonoTime()-started).inNanoseconds
echo best.cost
for bit in best.state: stdout.write(if bit: '1' else: '0')
stdout.write('\n')
stderr.writeLine(elapsed)
