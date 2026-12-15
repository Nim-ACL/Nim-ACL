# Temperature schedules

Interpolate a temperature or calibrate it from acceptance probability.

~~~nim
import atcoder/extra/heuristic/temperature
~~~

| Call | Arguments, result and constraints |
| --- | --- |
| `linearTemperature(start, finish, progress: float): float` | Linear interpolation. Endpoints are nonnegative and progress is in [0, 1]. |
| `geometricTemperature(start, finish, progress: float): float` | Interpolation in log space. Endpoints are positive and progress is in [0, 1]. |
| `temperatureFromLoss(loss, acceptProbability: float): float` | Temperature for accepting a positive loss with probability strictly between 0 and 1. |

All operations take O(1) time and extra space. They own no state, read no clock, and consume no RNG. Nonfinite or out-of-range inputs raise ValueError, as do outputs that overflow or underflow to zero when a positive finite result is required.

[Complete annealing examples](../../guide/heuristics.html)
