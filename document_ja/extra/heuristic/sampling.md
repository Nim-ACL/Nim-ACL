# 乱択と重み付き選択

呼出し側の乱数状態を使い、重みに従って近傍を選ぶ

~~~nim
import atcoder/extra/heuristic/sampling
~~~

| 呼出し | 引数・結果・制約 |
| --- | --- |
| `uniform01(rng: var Rand): float` | [0, 1)の53ビット乱数。時間・追加空間O(1)。 |
| `chooseWeighted(rng: var Rand, weights: openArray[float]): int` | 選んだ0-based添字。時間O(k)、追加空間O(1)。 |
| `prepareWeights(weights: openArray[float]): PreparedWeights` | 累積重みを所有する選択器。時間・追加空間O(k)。 |
| `chooseWeighted(rng: var Rand, weights: PreparedWeights): int` | 選んだ0-based添字。時間O(log k)、追加空間O(1)。 |

重みは有限の非負値で、少なくとも1つは正。無効な重みや未準備の選択器はValueError。極小の相対重みは丸めやアンダーフローの影響を受ける。準備は入力配列を保持せず、選択は乱数状態のみを進める。

[完全な焼きなまし使用例](../../guide/heuristics.html)
