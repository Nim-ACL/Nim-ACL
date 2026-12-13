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

全辺を追加した新しいグラフで `max_flow(s, t)` を1回呼びます。実行可能性の判定と残余最大流の計算は残余容量を更新します。全辺の追加後、最初に解く前に任意で `build` を呼べます。この間に `build` を繰り返しても需要辺は増えません。先に `can_flow` を呼んだり、解いたグラフを別の問い合わせに再利用したりしないでください。終点から始点への補助辺の容量 `Cap.high div 10` が必要量を制限しないことが条件です。

補助頂点2個と O(V) 本の辺を加え、[ACL MaxFlow](../../maxflow.html) を最大2回呼びます。下限がなければ直接ACL MaxFlowを使います。指定された需給での可否判定や費用最小化が目的なら [最小費用B-flow](bflow.html) を使います。

## 任意の事前構築

```nim
import std/options
import atcoder/extra/graph/maxflow_lowerbound

var capacityGraph = initMaxFlowLowerBound[int](3)
capacityGraph.add_edge(0, 1, 1, 4)
capacityGraph.add_edge(1, 2, 1, 4)
capacityGraph.build()
capacityGraph.build()
doAssert capacityGraph.max_flow(0, 2).get == 4
```
