# Move acceptance

Compare candidate scores for minimization or maximization while preserving integer precision.

~~~nim
import atcoder/extra/heuristic/acceptance
~~~

| Call | Arguments, result and constraints |
| --- | --- |
| `objectiveGain(before, after: float, direction: ObjectiveDirection): float` | Positive for an improvement, negative for a loss. Inputs and difference must be finite. |
| `acceptsGreedy(gain: float, acceptEqual = false): bool` | Accept positive gain, and ties when enabled. |
| `acceptsMetropolis(gain, temperature: float, rng: var Rand): bool` | Accept improvements and ties. Accept a loss with probability exp(gain/T). Reject losses at T=0. |
| `acceptsTransition[T: SomeInteger](before, after: T, direction: ObjectiveDirection, temperature: float, rng: var Rand): bool` | Compare exact integer scores. Convert only the loss magnitude to float for probability. |

All operations take O(1) time and extra space. Select minimize or maximize. Negative temperatures and nonfinite values raise ValueError. A draw is consumed only for a worsening move at positive temperature. The caller owns the search state and computes its scores.

[Complete annealing examples](../../guide/heuristics.html)
