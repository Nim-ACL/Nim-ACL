# Random sampling and weighted choice

Select neighborhoods by weight using caller-owned random state.

~~~nim
import atcoder/extra/heuristic/sampling
~~~

| Call | Arguments, result and constraints |
| --- | --- |
| `uniform01(rng: var Rand): float` | A 53-bit draw in [0, 1). O(1) time and extra space. |
| `chooseWeighted(rng: var Rand, weights: openArray[float]): int` | Selected zero-based index. O(k) time and O(1) extra space. |
| `prepareWeights(weights: openArray[float]): PreparedWeights` | Prepare an owning cumulative-weight table. O(k) time and extra space. |
| `chooseWeighted(rng: var Rand, weights: PreparedWeights): int` | Selected zero-based index. O(log k) time and O(1) extra space. |

Weights must be finite and nonnegative, with at least one positive weight. Invalid weights or an unprepared table raise ValueError. Extremely small relative weights can be affected by rounding or underflow. Preparation keeps its own cumulative weights. Sampling advances only the RNG.

[Complete annealing examples](../../guide/heuristics.html)
