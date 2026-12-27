# 手書き探索の差分・復元ランダムテスト

`when defined(naclStress):` 内で `atcoder/extra/debug/annealing_debug_case` をimportし、既存の `calcScore`、`calcDiff`、`apply`、`undo` と、独立スナップショット関数を登録します。探索ループ、温度、採択判定、乱数実装は変更不要です。通常実行側が入力を消費する場合は、既存の `main()` 呼出しを `when not defined(naclStress):` で保護してください。

```nim
when defined(naclStress):
  import atcoder/extra/debug/annealing_debug_case
  type State = int
  proc makeState(i: int): State = i
  proc score(s: State): int = s*s
  proc delta(s: State, m: int): int = 2*s*m+m*m
  proc apply(s: var State, m: int) = s+=m
  proc undo(s: var State, m: int) = s-=m
  proc snapshot(s: State): State = s
  proc generate(rng: var Rand): AnnealingInput[int,int] =
    result.initial = rng.rand(-10..10)
    for i in 0..<20:
      result.operations.add((rng.rand(-10..10), rng.rand(1)==1))
  debugAnnealingCase(generate, makeState, score, delta, apply, undo, snapshot)
```

入力はJSON往復可能な初期状態パラメータと採否付き操作列です。`makeState` は毎回独立した状態を作成してください。`calcDiff` は更新後−更新前の差分です。`validState` はキャッシュ等の検査、`validInput` は生成・縮小後の入力制約検査、`simpler` は問題固有の縮小操作です。浮動比較や論理状態比較は `sameScore`、`sameState` で指定できます。スナップショットは実際に独立した値を返してください。

仮更新時に最適化済み差分でキャッシュスコアも更新する実装については、`debugAnnealingAppliedCase(generate, makeState, calcScore, claimedScore, apply, undo, snapshot, ...)` を使用できます。`apply` は状態を変更してundo用tokenを返し、`undo` はtokenを受け取ります。全体の独立スコアと `claimedScore` を操作前後およびundo後に照合します。差分を独立に公開していないコードでapplyを二度実行したり、実際の乱数列を再利用したりする必要はありません。

既存の `debugCase` と同じ `,s`、seed、試行回数、保存入力再実行、型付き反例縮小、比較HTMLを使用します。生成器は探索用乱数とは分離してください。操作に乱数が必要な場合はseedなどの再現可能なパラメータを操作列に保存してください。`annealing` のimportは不要です。
