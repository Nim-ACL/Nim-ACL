import std/[random, math]
import atcoder/extra/heuristic/annealing

for k in TemperatureSchedule:
  let first = 100.0
  let last = if k == linearSchedule: 0.0 else: 0.01
  let schedule = initAnnealingSchedule(first, last, k)
  for i in 0..1000:
    let p = i.float / 1000
    let expected = if k == linearSchedule: linearTemperature(first, last, p)
                   else: geometricTemperature(first, last, p)
    doAssert schedule.temperatureAt(p) == expected
for direction in ObjectiveDirection:
  var rng1 = initRand(42)
  var rng2 = initRand(42)
  var current = 0'i64
  var best = current
  var score = initAnnealingScore(current, direction)
  var budget = initIterationBudget(10000)
  let schedule = initAnnealingSchedule(100.0, 0.01)
  while budget.nextStep():
    let proposed = if budget.steps == 1: int64.low
                   elif budget.steps == 2: int64.high
                   else: rng1.rand(-1000..1000).int64
    if budget.steps > 2: doAssert rng2.rand(-1000..1000).int64 == proposed
    let temperature = schedule.temperatureAt(budget.progress)
    let accept = acceptsTransition(current, proposed, direction, temperature, rng1)
    let decision = score.consider(proposed, temperature, rng2)
    if accept:
      current = proposed
      best = if direction == maximize: max(best,current) else: min(best,current)
    doAssert (decision != rejected) == accept
    doAssert score.current == current and score.best == best
  doAssert rng1.next == rng2.next
var r = initRand(7)
var s = initAnnealingScore(0.0, maximize)
doAssert s.consider(1.0, 0.0, r) == newBest
doAssert s.consider(0.0, 0.0, r) == rejected
doAssert s.consider(1.0, 0.0, r) == accepted
for x in [-1.0, 2.0, NaN]:
  try:
    discard initAnnealingSchedule(1.0, 0.1).temperatureAt(x)
    doAssert false
  except ValueError: discard
echo "annealing score, schedule, exact integer endpoints and RNG parity PASS"
