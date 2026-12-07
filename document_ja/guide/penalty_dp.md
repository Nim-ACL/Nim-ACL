# 個数制約とペナルティDP

パスから端点を共有しない辺をちょうどK本選び、重み和を最大化する学習例です。
個数制約がなければ2状態の線形DPで十分です。ここでは既存の`maxRight`と
個数付きDPを組み合わせ、専用ラッパーを新設せずに個数制約を扱います。

## 動く最小例

```nim
# Learning example: exact-cardinality path matching with integer penalties.
# 64-bit int; n<=100000 and sum(abs(weights))<=10^12 keep intermediates in range.
import atcoder/extra/other/binary_search

type Best = tuple[value, count: int]
proc better(a, b: Best): Best =
  if a.value != b.value:
    if a.value > b.value: a else: b
  else:
    if a.count >= b.count: a else: b # choose MORE at a tie
proc penalized(weights: seq[int], penalty: int): Best =
  var previous, beforePrevious: Best
  for weight in weights:
    let take = (beforePrevious.value + weight - penalty, beforePrevious.count + 1)
    let current = better(previous, take)
    beforePrevious = previous
    previous = current
  previous
proc exactMatching(weights: seq[int], k: int): int =
  static: doAssert sizeof(int) >= 8
  doAssert weights.len <= 100000 and k in 0 .. (weights.len + 1) div 2
  if k == 0: return 0
  var bound = 1
  for weight in weights:
    doAssert weight >= -1000000000000 and weight <= 1000000000000
    bound += abs(weight)
  doAssert bound <= 1000000000001
  let penalty = maxRight(proc(x: int): bool = penalized(weights, x).count >= k,
                         -bound .. bound)
  let best = penalized(weights, penalty)
  best.value + penalty * k

doAssert exactMatching(@[5, 100, 5], 1) == 100
doAssert exactMatching(@[5, 100, 5], 2) == 10
doAssert exactMatching(@[-5, -1, -2], 2) == -7
```

`Best`はペナルティ適用後の値と選択数です。同値では選択数が多い方を使います。
ペナルティが大きいほど選択数は減るため、選択数がK以上となる最後の整数を探します。
最後に`penalty*K`を戻します。DPの状態はO(1)、時間はO(N log(1+Σ|w|))です。
ただしこの版は`maxRight`へseqを捕捉したcallbackを渡すため、処理系によって
seqのコピー・closure環境が生成されます。追加空間を一律にO(1)とは保証しません。
整数のまま処理し、浮動小数点のepsilonや同点判定に依存しません。

## 適用できる理由

K本の最適値をF(K)とします。サイズK-1とK+1の最適マッチングの対称差から、
大きい方の辺が1本多い交互パスを1つ交換すると、サイズKのマッチングが2つできます。
重みの合計は変わらないため、`2*F(K) >= F(K-1)+F(K+1)`です。
この凹性により整数の限界差分をペナルティに選べます。同点時の個数規則も復元に必要です。

## 使い分けと反例

小さいN・Kなら通常のO(NK)DPの方が書きやすく、復元も直接行えます。
この手法を任意のDPへ適用することはできません。例えば個数別の値が`[0,0,10]`なら、
ペナルティの包絡から個数1の値を戻すと5になり、本来の0を得られません。
凹性や単調性の証明を共通ライブラリのbinary searchへ任せないでください。

この例は解説用で、パスの個数別最適値をすべて線形時間で求める実装ではありません。
より強い計算量・区間クエリは未対応として対応表に残します。

[Alien Trick講座](https://info.atcoder.jp/entry/algorithm_lectures/alien_trick) ·
[パス上のマッチング講座](https://info.atcoder.jp/entry/algorithm_lectures/matching_on_path) ·
[区間データ構造との使い分け](range_queries.html)

`tests/documentation/penalty_dp.nim`は3280入力について独立した部分集合全探索と比較します。

## callbackの費用

Nim1.6.20のchecked生成C++では、捕捉したweightsに`genericSeqAssign`が生成されました。
この解説例を無条件に最速・無割当とは推奨しません。大きい入力でその費用を避けたい場合は、
openArrayを受ける通常procと手書きの二分探索を使う方法も比較します。
正式性能の認証ではなく、生成コードから確認した所有権上の注意です。

## 捕捉しない版

次の版は同じDPをopenArrayで受け、callbackを作りません。配列・seqから呼べます。
Nimのclosureコピーに依存せず、DP作業領域はO(1)です。速度比は正式測定していません。

```nim
# Learning example: exact-cardinality path matching with integer penalties.
# 64-bit int; n<=100000 and sum(abs(weights))<=10^12 keep intermediates in range.

type Best = tuple[value, count: int]
proc better(a, b: Best): Best =
  if a.value != b.value:
    if a.value > b.value: a else: b
  else:
    if a.count >= b.count: a else: b # choose MORE at a tie
proc penalized(weights: openArray[int], penalty: int): Best =
  var previous, beforePrevious: Best
  for weight in weights:
    let take = (beforePrevious.value + weight - penalty, beforePrevious.count + 1)
    let current = better(previous, take)
    beforePrevious = previous
    previous = current
  previous
proc exactMatching(weights: openArray[int], k: int): int =
  static: doAssert sizeof(int) >= 8
  doAssert weights.len <= 100000 and k in 0 .. (weights.len + 1) div 2
  if k == 0: return 0
  var bound = 1
  for weight in weights:
    doAssert weight >= -1000000000000 and weight <= 1000000000000
    bound += abs(weight)
  doAssert bound <= 1000000000001
  var lower = -bound
  var upper = bound
  while upper - lower > 1:
    let middle = lower + (upper - lower) div 2
    if penalized(weights, middle).count >= k: lower = middle
    else: upper = middle
  let best = penalized(weights, lower)
  best.value + lower * k

doAssert exactMatching(@[5, 100, 5], 1) == 100
doAssert exactMatching(@[5, 100, 5], 2) == 10
doAssert exactMatching(@[-5, -1, -2], 2) == -7
```
