# 流量下限つき最大流（試験的）

> v0.5.3では構築時に診断出力が出るため、標準出力の一致が必要な提出には注意してください。

流量の下限と上限を指定した辺を持つグラフで、始点から終点への最大流を求める試験的な実装です。

## 最小例

```nim
import std/options
import atcoder/extra/graph/maxflow_lowerbound

var g = initMaxFlowLowerBound[int](2)
g.add_edge(0, 1, 2, 5)
doAssert g.max_flow(0, 1).get == 5
```

## APIと前提

`initMaxFlowLowerBound[Cap](n)` で初期化し、`add_edge(u, v, low, high)` を追加します。頂点は 0 始まりで自己ループを使わず、`0 <= low <= high` とします。容量差・頂点の収支には符号付き整数型を使い、中間値を範囲内に収めてください。

新しいグラフに辺を追加してから、`max_flow(s, t)` を一度呼ぶ使い方を対象とします。内部で可否判定と残余グラフでの最大流を実行します。判定と計算は残余容量を変更するため、`build` や `can_flow` を事前に別呼び出ししたり、別クエリを同じ状態で実行したりしないでください。終点から始点に追加する補助辺の容量は `Cap.high div 10` です。これが必要なフローを制限する入力は対象外です。

補助頂点2個と O(V) 本の辺を加え、[ACL MaxFlow](../../maxflow.html) を最大2回呼びます。下限がなければ直接ACL MaxFlowを使います。指定された需給での可否判定や費用最小化が目的なら [最小費用B-flow](bflow.html) を使います。
