# Search budget

Manage an iteration or monotonic-clock budget.

~~~nim
import atcoder/extra/heuristic/budget
~~~

| Call | Arguments, result and constraints |
| --- | --- |
| `initIterationBudget(iterations: int): SearchBudget` | Attempt limit. Zero runs no attempts. Negative limits raise ValueError. |
| `initTimeBudget(milliseconds: int, reserveMs = 0, checkEvery = 64): SearchBudget` | Budget from construction time. Reserve is within the total, sampling interval is positive. Invalid settings raise ValueError. |
| `nextStep(budget: var SearchBudget): bool` | Consume one attempt when possible, including an invalid proposal. Time mode checks the clock at the configured interval. |
| `refreshTime(budget: var SearchBudget)` | Check the time without consuming an attempt. Iteration mode is unchanged. |
| `progress(budget: SearchBudget): float` | Cached progress in [0, 1]. A single iteration has progress zero. |
| `steps(budget: SearchBudget): int` | Attempts consumed. |
| `stop(budget: var SearchBudget)` / `stopped(budget: SearchBudget): bool` | Set the stop flag or read its cached state. |

Every operation uses O(1) time and extra space. The budget is a value and only var operations update it. Clock reads use monotonic time. Time control is cooperative, so leave room for a slow move and output.

[Complete annealing examples](../../guide/heuristics.html)
