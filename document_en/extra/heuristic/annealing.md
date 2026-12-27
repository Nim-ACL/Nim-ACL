---
title: Annealing score bookkeeping
---

`annealing` reuses the acceptance, budget, temperature and sampling primitives. The search loop owns the state and the neighborhood.

```nim
import std/random
import atcoder/extra/heuristic/annealing
var rng = initRand(42)
var score = initAnnealingScore(0, maximize)
let schedule = initAnnealingSchedule(5.0, 0.1)
var budget = initIterationBudget(1000)
while budget.nextStep():
  let proposed = score.current + rng.rand(-1..1)
  if score.consider(proposed, schedule.temperatureAt(budget.progress), rng) == newBest:
    # Save an independent state snapshot if required.
    discard
echo score.best
```

`consider` returns `rejected`, `accepted`, or `newBest`. The caller owns apply/undo and best-state snapshots. Built-in integer scores retain exact comparisons; floating-point scores and their difference must be finite. The caller is responsible for computing a representable proposed score.

Choose `linearSchedule` or `geometricSchedule` at initialization. The geometric schedule caches the endpoint logarithms. Custom temperature functions and `initTimeBudget` are also supported.
