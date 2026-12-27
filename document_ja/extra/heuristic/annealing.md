---
title: 焼きなましのスコア管理
---

`annealing` は既存の採択判定、探索予算、温度関数、乱数サンプリングをまとめて利用できる補助モジュールです。状態と近傍の表現は利用者が選びます。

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
    # 必要であれば現在状態の独立したスナップショットを保存する。
    discard
echo score.best
```

`consider` は `rejected`、`accepted`、`newBest` のいずれかを返し、採択時だけ現在スコアを更新します。状態のapply/undoと最良解の保存は利用者が行います。整数スコアの比較は既存の正確な整数採択判定を用います。浮動小数点スコアと差分は有限値を前提とします。スコア差分の加算におけるoverflowは利用者の契約です。

`initAnnealingSchedule` は `linearSchedule` または `geometricSchedule` を選択できます。後者は対数を初期化時に計算します。独自温度関数や `initTimeBudget` も使用できます。
