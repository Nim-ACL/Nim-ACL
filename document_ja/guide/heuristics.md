# AHC探索と独立候補

## 目的から選ぶ

| 目的 | ライブラリ | 選ぶ条件 |
|---|---|---|
| 山登り・焼きなまし | 探索部品を組み込んだNimループ | 状態、スコア計算、近傍をループ側で管理する。 |
| 乱数 | `std/random` | 同じseedだけでなく乱数消費順も固定する。 |

## 前提条件と使い分け

初回収録は協調式の探索予算、乱択、温度、受理判定です。ループと状態は呼出し側が管理します。整数スコアの最良値は元の型で比較し、最小化・最大化を明示します。最良解は独立して保存し、取消し時は変更した状態とキャッシュを復元します。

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

## 二値列で全評価・差分・rollbackを比較する

[二値列の完全なプログラム](https://github.com/Nim-ACL/Nim-ACL/blob/master/examples/heuristic/binary_path_annealing.nim)では、各位置で希望ビットと異なる場合、および隣同士のビットが異なる場合にコストがかかります。1ビットか隣接2ビットを反転する近傍を使い、最良解を独立して保存します。

最初の入力行は長さ、反復数、seed、方式です。続く3行は希望ビット列、各位置の不一致重み、各境界の重みです。標準出力に最良コストとビット列、標準エラーに探索時間のナノ秒値を出力します。

```text
4 600 7 delta
0101
6 6 6 6
1 1 1
```

- `rescore` は反転を適用し、全スコアを O(n) で計算してから、棄却なら元に戻します。
- `delta` は状態を変更する前に差分を求めます。反転位置の項と両端の境界だけが変化します。反転した2ビットの間の境界コストは一定です。
- `rollback` は局所コストを変更の前後で比較します。同じ反転で元に戻せます。逆操作に追加情報が要る近傍では、その情報を忘れず保持してください。

ローカル対照では、同じseedごとに3方式で最良コストとビット列が一致しました。Apple M2で長さ1,024、18,000反復の場合、seedごとの中央値は全評価が1反復あたり約2.14～2.30 µs、局所評価の2方式は約0.079～0.083 µsでした。同じ近傍・seed・温度・反復数でこの教材を比較した値です。同一時間での探索品質と実ジャッジ性能は未測定です。この二値列には2状態DPの厳密解があり、探索結果との比較にも使えます。

[AtCoder公式ヒューリスティック入門解説](https://img.atcoder.jp/intro-heuristics/editorial.pdf) · [ライブラリ索引](../index.html)

## Beamの状態管理

Beamでは状態が小さいうちは全体コピーで始められます。状態が大きく操作が短い場合は、親IDと操作を残す方式でコピーを減らせますが、状態の復元と祖先の保持が必要です。可逆操作なら探索木をたどりながら一つの可変状態を再利用できます。同点の順序は固定し、ハッシュが一致して候補を捨てる前に実状態も比較します。幅、評価値、重複除去はそれぞれ探索結果に影響します。 [RafbillのAHC021解説](https://atcoder.jp/contests/ahc021/editorial/6681?lang=ja)

## 近傍を選び、Beamでは必要な状態だけを確定する

制約を満たす貪欲な初期解と、独立に再計算できる評価関数から始めます。小さな決定的入力で確認し、局所改善・差分評価を順に試し、悪化する中間状態を経由したい場合に焼きなましを導入します。最良状態は現在状態とは別に保持します。温度と再スタートの調整に使わなかった入力やseedで、同じ時間のスコア分布、反復数、受理数を比較します。

二進列の例では区間を反転しても内部の隣接辺の費用は変わりません。差分に必要なのは区間内の要素と両端の辺で、計算量は区間長に比例します。境界費用が強いと、一要素の反転が悪化する場所でも、連続した複数要素を反転するとまとめて改善する場合があります。滑らかな入力には一・二要素の変更で十分な場合があります。

| 40 ms、5 seed | 一点反転 | 一・二点 | 区間を混合 | 序盤に区間を重視 |
|---|---:|---:|---:|---:|
| 滑らか | 1529 | 1526 | 1527 | 1526 |
| 境界費用が強い | 3532 | 3329 | 3106 | 3118 |
| ブロック状 | 1516 | 1245 | 1072 | 1081 |

M2でのコスト中央値で小さい方が良い値です。厳密DPは1526、3103、1072。境界費用の強い入力では区間の混合が一点反転より試行数が少なくても改善しました（478,133対604,293）。区間長と混合比率はこの例の条件です。以前の別入力の時間比較では境界費用が強い場合10 msで4032、100 msで3569、300 msで3567でした。再スタートの独立した比較の100 ms単一探索は3583で、この入力では短い再スタートより良好でした。

Beamでは完全状態と、親ID・操作・評価値・任意のハッシュだけを持つ軽量候補を分けます。旧層を読み取り専用にし、軽量候補で評価と選択を行い、生存者だけ完全状態を構築またはコピーします。同点順序を明示し、保存した操作と安定したIDから経路を復元します。ハッシュは照合の候補を絞るために使い、厳密な重複除去では対応する状態も比較します。評価に完全状態が必要な問題や、操作の再生費用が大きい問題では有利とは限りません。

```text
旧層 → (親, 操作, 評価, ハッシュ) → 生存者を選択 → 生存状態を確定
                    └→ ハッシュ一致時は必要に応じ状態も照合
```

既存の深さ512・幅128の比較では、全候補コピー15.29 ms、生存者のみ10.21 ms、親IDで全経路を再生49.77 msで、経路とスコアは一致しました。新しい10 msの層境界比較では、256 B状態は両方式で幅192。4096 B状態の調整用グリッドでは全コピーが幅24、生存者のみが幅96でした。評価seedの各試行は256段を完了し、中央値はいずれも994。幅が広がり候補数は増えましたが、この例の中央値は改善しませんでした。制限時点は層間で確認し、途中終了時には残りを貪欲に構築します。

完全例はexamples/heuristic/neighborhood_design.nimとexamples/heuristic/beam_budget_paths.nimです。既存BeamとZobristを使い、独立採点と経路復元は問題固有のコードに残します。更新と取消しが安い問題では、Euler tourで共通の親経路を利用する設計も検討できます。完全な評価が重い問題では、軽い評価で絞った後に厳密な評価を行う設計もあります。 [AHC021解説](https://atcoder.jp/contests/ahc021/editorial/6681?lang=ja) · [AHC043解説](https://atcoder.jp/contests/ahc043/editorial/12355)

### 反復速度と探索品質を別々に読む

M2の長さ1,024の反復時間比較では、全評価が約2.14～2.30 µs、局所評価が約0.079～0.083 µsで、差は約27～29倍でした。別の30 ms比較では同じ長さのコスト中央値が、全評価2,636、差分2,554、rollback 2,554.5でした。反復時間と解の品質は別の測定値です。

40 msの近傍比較は独自の入力・seedで、境界費用の強い入力の中央値が3,532から3,106へ約12.06%改善しました。4 KiB状態の10 msのBeam比較では幅を4倍にでき、コスト中央値は994のままでした。状態の大きさ、確定費用、経路の再生費用を見て方式を選びます。各数値は条件が異なるため、単一の速度または品質の改善率にはまとめません。


[焼きなましスコア管理](../extra/heuristic/annealing.html) · [差分・復元検証](../extra/debug/annealing_check.html) · [探索履歴](../extra/debug/annealing_trace.html)

## オフライン比較とパラメータ探索

`python3 tools/ahc/tune.py batch experiment.json output-batch` で複数ケース・seedの一括比較、`python3 tools/ahc/tune.py run experiment.json output-tuning` で有限グリッド探索を行えます。外部scorerによるスコアを使用し、探索・選定・未使用評価を分離します。JSON設定例と詳細はリポジトリの `tools/ahc/README.md` を参照してください。

[近傍統計](../extra/debug/annealing_profile.html) で段階別の採択率・利得・明示計測時間、[実験パラメータ](../extra/heuristic/experiment_parameters.html) で既存手書きコードの設定を扱えます。通常実行のコードからは観測と設定読取をコンパイル時に除去できます。

試用セッションで `tools/ahc/ahc_preview.vim` をsourceすると、空いている場合にのみ `,b` と `,p` を割り当てます。ソースと同名の `.ahc.json` を用意し、バックグラウンド実験を実行します。中断・再開は `:NaclAhcStop`・`:NaclAhcResume`。既存の `,s`・`,d` は正当性検証と単一探索可視化に利用します。
