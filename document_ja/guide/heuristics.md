# AHC探索と独立候補

## 目的から選ぶ

| 目的 | ライブラリ | 選ぶ条件 |
|---|---|---|
| 既存の山登り・焼きなまし | 通常のNimループ・AHC候補 | 統合済みの汎用SA moduleはない。新候補は独立保存。 |
| 乱数 | `std/random` | 同じseedだけでなく乱数消費順も固定する。 |

## 前提条件と使い分け

新AHC候補は小さな温度・予算・採否・乱択・beam選別・Zobrist部品と任意runnerの二層です。正式な時間・RSS認証が未完了のため、この統合索引の公開APIには追加していません。候補ブランチのexamples/heuristicに手書き・部品・runnerの使用例があります。整数スコアは整数のまま最良解を比較し、raw deltaの最大化・最小化の向きを明示します。cloneは独立した最良解、undoは状態とキャッシュの復元を保証する必要があります。

## 使用例と詳細仕様

各リンク先の最小例・型指定・計算量を参照してください。

[ライブラリ索引](../index.html)

## 2種類の近傍と差分評価

最初の例は差分で新スコアを求め、受理したときだけ状態を変更します。準備済み重みは分岐ごとに直接渡します。2つ目は交換を先に適用し、棄却時に逆操作を行います。最良解は独立した列または値型の配列に保存します。スコア幅は例の入力制約から確認しています。

[探索予算](../extra/heuristic/budget.html) · [乱択と重み付き選択](../extra/heuristic/sampling.html) · [温度スケジュール](../extra/heuristic/temperature.html) · [受理判定](../extra/heuristic/acceptance.html)

~~~nim
import std/[os, random]
import atcoder/extra/heuristic/[acceptance, budget, temperature, sampling]

const cost = [[12,4,10,8],[7,8,5,11],[9,6,11,3],[8,10,4,9]]
const offset = 9_007_199_254_740_992'i64
# Each term is in 0..12, each proposal subtracts two terms and adds two.
# The exact objective is in offset..offset+48, safely inside int64.
static:
  for row in cost:
    for term in row: doAssert term in 0..12
  doAssert offset <= high(int64) - 48

proc snapshot(order: seq[int]): seq[int] =
  result = newSeq[int](order.len)
  for i, job in order: result[i] = job

proc score(order: seq[int]): int64 =
  result = offset
  for i, job in order: result += int64(cost[i][job])

var rng = initRand(42)
var budgetState = if paramCount() == 0: initIterationBudget(1024)
                  else: initTimeBudget(100, reserveMs=10, checkEvery=32)
let early = prepareWeights([3.0, 1.0])
let late = prepareWeights([1.0, 3.0])
var current = @[0,1,2,3]
var best = snapshot(current)
var currentScore = score(current)
var bestScore = currentScore
while budgetState.nextStep():
  let progress = budgetState.progress
  let neighborhood =
    if progress < 0.6: chooseWeighted(rng, early)
    else: chooseWeighted(rng, late)
  let i = rng.rand(current.high)
  let j = if neighborhood == 0: rng.rand(current.high)
          else: (i + 1) mod current.len
  if i == j: continue
  let removedCost = int64(cost[i][current[i]]) + int64(cost[j][current[j]])
  let addedCost = int64(cost[i][current[j]]) + int64(cost[j][current[i]])
  let after = currentScore + (addedCost - removedCost)
  let t = geometricTemperature(5.0, 0.1, progress)
  if acceptsTransition(currentScore, after, minimize, t, rng):
    swap(current[i],current[j])
    currentScore = after
    if after < bestScore:
      best = snapshot(current)
      bestScore = after
doAssert score(best) == bestScore
doAssert score(current) == currentScore
echo bestScore - offset, " ", best
~~~

## 適用後に棄却した場合のrollback

~~~nim
## Apply a proposal in place, then undo it on rejection.
import std/[algorithm, random]
import atcoder/extra/heuristic/[acceptance, budget, sampling, temperature]

const cost = [[12, 4, 10, 8], [7, 8, 5, 11], [9, 6, 11, 3], [8, 10, 4, 9]]
type Assignment = array[cost.len, int]

proc score(state: Assignment): int =
  for i, job in state:
    result += cost[i][job]

var rng = initRand(42)
var searchBudget = initIterationBudget(1_024)
let weights = prepareWeights([3.0, 1.0])
var current: Assignment = [0, 1, 2, 3]
var best = current
var currentScore = score(current)
var bestScore = currentScore
var rejected = 0

while searchBudget.nextStep():
  let i = rng.rand(current.high)
  let j =
    if chooseWeighted(rng, weights) == 0: rng.rand(current.high)
    else: (i + 1) mod current.len
  if i == j: continue

  # Only the two assigned rows change. The score of any assignment is 0..48.
  let oldTerms = cost[i][current[i]] + cost[j][current[j]]
  let newTerms = cost[i][current[j]] + cost[j][current[i]]
  let proposedScore = currentScore + (newTerms - oldTerms)
  swap(current[i], current[j])
  let temp = geometricTemperature(5.0, 0.1, searchBudget.progress)
  if acceptsTransition(currentScore, proposedScore, minimize, temp, rng):
    currentScore = proposedScore
    if currentScore < bestScore:
      best = current
      bestScore = currentScore
  else:
    swap(current[i], current[j])
    inc rejected

  when not defined(release):
    doAssert score(current) == currentScore

# The fixed-seed example visits both outcomes. Use exhaustive search as a
# small independent check of the retained best assignment.
var permutation: Assignment = [0, 1, 2, 3]
var exact = int.high
while true:
  exact = min(exact, score(permutation))
  if not nextPermutation(permutation): break
doAssert rejected > 0 and bestScore == score(best) and bestScore == exact
echo bestScore, " ", best
~~~

固定seed・固定反復で正当性を検証しました。時間予算での起動経路は動作確認済みです。時間制約下の探索品質と正式性能は未測定です。runner、近傍統計、Beam、Zobristの実装は別系列です。
