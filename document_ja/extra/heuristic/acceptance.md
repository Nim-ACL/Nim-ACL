# 受理判定

最小化・最大化の候補を整数の精度を保って比較する

~~~nim
import atcoder/extra/heuristic/acceptance
~~~

| 呼出し | 引数・結果・制約 |
| --- | --- |
| `objectiveGain(before, after: float, direction: ObjectiveDirection): float` | 改善なら正、悪化なら負。入力と差は有限。 |
| `acceptsGreedy(gain: float, acceptEqual = false): bool` | 正の改善を受理。設定により同値も受理。 |
| `acceptsMetropolis(gain, temperature: float, rng: var Rand): bool` | 改善・同値を受理し、悪化をexp(gain/T)で受理。T=0で悪化を拒否。 |
| `acceptsTransition[T: SomeInteger](before, after: T, direction: ObjectiveDirection, temperature: float, rng: var Rand): bool` | 整数を同じ型で比較し、悪化幅だけをfloatへ変換して受理判定。 |

全操作は時間・追加空間O(1)。`minimize`／`maximize`で方向を選ぶ。負の温度や非有限値はValueError。乱数を消費するのは正温度で悪化した場合のみ。局所状態とスコアの算出は呼出し側が管理する。

[完全な焼きなまし使用例](../../guide/heuristics.html)
