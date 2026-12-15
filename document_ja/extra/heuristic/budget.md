# 探索予算

反復数または単調時計による探索予算を管理する

~~~nim
import atcoder/extra/heuristic/budget
~~~

| 呼出し | 引数・結果・制約 |
| --- | --- |
| `initIterationBudget(iterations: int): SearchBudget` | 反復上限。0は実行なし、負数はValueError。 |
| `initTimeBudget(milliseconds: int, reserveMs = 0, checkEvery = 64): SearchBudget` | 初期化からの時間予算。予備時間は0〜総時間、確認間隔は正数。設定が不正ならValueError。 |
| `nextStep(budget: var SearchBudget): bool` | 次の試行を消費できれば真。無効な近傍も1試行。時間モードは間隔ごとに時計を確認。 |
| `refreshTime(budget: var SearchBudget)` | 試行を消費せず時刻を確認。反復モードでは変化なし。 |
| `progress(budget: SearchBudget): float` | 最後に保存した0〜1の進捗。反復1回だけなら0。 |
| `steps(budget: SearchBudget): int` | 消費した試行数。 |
| `stop(budget: var SearchBudget)` / `stopped(budget: SearchBudget): bool` | 停止を設定、または保存済みの停止状態を取得する。 |

全操作は時間・追加空間O(1)。予算は値型で、var引数の状態のみを更新する。時刻を読む操作は単調時計を使う。協調停止なので長い近傍の実行時間も見込んで余裕を取る。

[完全な焼きなまし使用例](../../guide/heuristics.html)
