# ハンガリアン法による最小費用割当

N人にN個の仕事を一つずつ、重複なく割り当て、費用の総和を最小にします。旧ページの「最大化」は実装の向きと逆でした。

## 最小実行例

```nim
import atcoder/extra/graph/hungarian
let costs = @[@[4,1,3], @[2,0,5], @[3,2,2]]
let (minimumCost, job) = hungarian(costs)
doAssert minimumCost == 5
var sum = 0
var seen = newSeq[bool](costs.len)
for person in 0..<costs.len:
  doAssert job[person] >= 0 and job[person] < costs.len
  doAssert not seen[job[person]]
  seen[job[person]] = true
  sum += costs[person][job[person]]
doAssert sum == minimumCost
```

## 推奨API・返り値

`hungarian(costs)`、または `costs.hungarian()` は `(最小費用,割当先seq)` を返します。job[i]が人iの仕事番号です。上例は独立した全順列探索とも比較します。複数の最適解のうち、どの置換を選ぶかは規定しません。

最大化したい場合は各費用を符号反転して最小化し、返った総費用をもう一度反転します。その際は最小整数の符号反転や総和のオーバーフローを避けてください。APIへ新しいmodeや別名を追加していません。

## 前提条件と型

このページで保証する入力は、**N>=1の正方行列、intの有限な費用**です。行の長さを統一し、費用・差分・potential・総和をすべてintに収めます。有限の費用と未設定の状態を区別するため、`inf` のimportは不要です。負の費用も扱います。

宣言はgeneric[T]ですが、現行実装のpotentialと作業配列にはint固定のものがあります。この宣言だけを根拠に、floatや任意精度型を一般にサポートすると説明しません。

空行列はA[0]参照があり対象外です。非正方行列も推奨契約に含めません。特に余った列の割当回収で負の添字を生じる経路があります。長方形の割当は、問題に応じたdummy行/列で正方へ変換するか、[MinCostFlow](../../mincostflow.html)で必要な割当数をモデル化してください。禁止辺を大きな定数で置き換えるだけでは、実現不能を自動判定できません。

## 計算量・使い分け・検証

正方入力でO(N³)時間、入力を除く補助領域はO(N)、入力行列はO(N²)です。入力は書き換えません。大きさ10^8という旧記載は、この三乗時間・二乗領域の保証と両立する実用上限ではないため削除しました。

辺数だけを最大化するなら[Hopcroft–Karp](hopcroft_karp.html)、流量制約や不完全な割当ならMinCostFlowを選びます。既存の[Library Checker Assignment Problem](https://judge.yosupo.jp/problem/assignment)用プログラムは `src/verify/extra/graph/yosupo_assignment_problem_test.nim` です。

最小例と、負費用・同点を含む145個の小さい正方入力を独立全順列oracleと比較し、Nim 1.6.20/2.2.4/2.2.10で確認します。これはローカル検証であり、新たなオンラインACや長方形への対応追加を意味しません。

## 整数の上限付近にある有限費用

探索中、未訪問の各列について、到達済みの行からの被約費用の最小値を保持します。初めて見た被約費用は `high(int) div 2` より大きくても登録します。未訪問列の最小値でポテンシャルを更新するため、等号辺での増加路という従来の不変条件を保てます。時間は O(n³)、入力以外の作業領域は O(n) です。

H = high(int) div 2 とすると、`@[@[0, 0], @[H+1, H+1]]` の正しい最小費用は H+1 で、中間値も `int` に収まります。旧実装では未初期化の列に置いた番兵値が更新幅を抑え、H を返す場合がありました。被約費用、ポテンシャル、総費用、返却時の符号反転は引き続き `int` に収まる必要があります。
