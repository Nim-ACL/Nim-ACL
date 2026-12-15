# 温度スケジュール

進捗に応じて温度を補間し、受理確率から温度を求める

~~~nim
import atcoder/extra/heuristic/temperature
~~~

| 呼出し | 引数・結果・制約 |
| --- | --- |
| `linearTemperature(start, finish, progress: float): float` | 線形補間。端点は非負、進捗は0〜1。 |
| `geometricTemperature(start, finish, progress: float): float` | 対数領域で補間。端点は正、進捗は0〜1。 |
| `temperatureFromLoss(loss, acceptProbability: float): float` | 正の悪化幅を確率0〜1の開区間で受理する温度を求める。 |

全操作は時間・追加空間O(1)。所有する状態、時計へのアクセス、乱数消費はない。非有限の入力と不正な範囲はValueError。正の有限値が必要な結果で0へのアンダーフローやオーバーフローが起きた場合もValueError。

[完全な焼きなまし使用例](../../guide/heuristics.html)
