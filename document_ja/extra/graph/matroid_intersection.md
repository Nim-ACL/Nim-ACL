# 非重み付きマトロイド交差

同じ台集合 E 上で、二つのマトロイドの両方に独立な集合を要素数最大にします。Nim-ACL の `maximumCommonIndependentSet` は、要素を `0..<size` で表し、結果を昇順の要素番号で返します。

## マトロイドと貪欲法

マトロイドの独立集合族は次を満たします。

- 空集合は独立。
- 独立集合の任意の部分集合も独立。
- 独立な A と B が |A| < |B| を満たすとき、B から A に追加して独立性を保てる要素がある。

一つのマトロイドでは、重い要素から独立性を保てるものを追加すると最大重み基を求められます。二つの独立集合族の共通部分には交換公理が成り立つとは限りません。例えば辺 (0,0)、(0,1)、(1,0) を持つ二部グラフで (0,0) を選ぶと追加できませんが、後ろの2辺を選べば大きさ2になります。

| 種類 | 要素 | 独立性の判定 |
|---|---|---|
| 分割 | グループに属する要素 | どのグループも選択数が上限以内 |
| グラフィック | 無向グラフの辺 | 選択辺が森。DSUで閉路を検出 |
| 線形 | 体上の列ベクトル | 選択列が線形独立。消去法で列数と階数を比較 |

## 交換グラフ

現在の共通独立集合を I とします。第1側でそのまま追加できる未選択要素を始点に、第2側で追加できる要素を終点にします。第1側の交換で独立性を保てるときは選択済みから未選択へ辺を張り、第2側の交換では逆向きに張ります。

幅優先探索で辺数最小の増加路を求め、その経路上の選択状態を反転します。最短増加路の交換で両側の独立性が保たれ、要素数が1増えます。増加路がなければ最大です。実装は交換辺を保存せず、必要なときに判定します。

## 実装例

色ごとの辺数上限を守りながら、頂点4個の例でできるだけ多く辺を選びます。DSUは呼び出しごとに空から作ります。

```nim
import atcoder/dsu
import atcoder/extra/graph/matroid_intersection

let edges = @[(u: 0, v: 1, color: 0), (u: 1, v: 2, color: 0),
              (u: 2, v: 3, color: 1), (u: 0, v: 2, color: 2)]

proc respectsColors(selected: openArray[bool]): bool =
  var used: array[3, bool]
  for i, take in selected:
    if take:
      let color = edges[i].color
      if used[color]: return false
      used[color] = true
  true

proc isForest(selected: openArray[bool]): bool =
  var components = initDSU(4)
  for i, take in selected:
    if take:
      let e = edges[i]
      if components.same(e.u, e.v): return false
      discard components.merge(e.u, e.v)
  true

let chosen = maximumCommonIndependentSet(edges.len, respectsColors, isForest)
doAssert chosen.len == 3
```

ABC399 G の色区間を一つ固定した場合は、使用できる辺を台集合として、色が重ならない分割マトロイドと森のグラフィックマトロイドを交差させます。結果が頂点数−1なら全域木です。多数の区間を扱う問題全体では、区間更新や線形表現を利用する解法もあります。 [ABC399 G公式解説](https://atcoder.jp/contests/abc399/editorial/12569)

二部マッチングは、左端点ごとの上限1と右端点ごとの上限1を課す二つの分割マトロイドの交差です。この問題だけを解く場合は専用のHopcroft–Karpの方が適します。

## 計算量と規模

n を要素数、r を答えの要素数とすると、走査数と独立性判定回数は最悪 O((r+1)n²)、補助領域は O(n) です。各独立性判定が O(n) なら、判定を含む時間の上界は O((r+1)n³) になります。判定は渡された真偽列を読み取り、有効期間を越えて保存せず、同じ選択には同じ結果を返してください。

前回のM2予備測定では、243辺の二分割例で17,089回の判定と約6.47 msを要しました。この値は安価な判定を使った代表例です。要素数が数百の範囲でも、消去法のように独立性判定が重いときは判定回数と費用を見積もってください。
