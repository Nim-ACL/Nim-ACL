# 下限制約付き最小費用流（旧実装）

下限付きのフローが実行可能かを判定します。追跡済みのGeneralized実装を使い、明示buildを繰り返しても需要辺を重複させません。

頂点ごとに供給量・需要量を定め、下限と上限を満たす最小費用フローが必要なら、[最小費用B-flow](bflow.html) の `initBFlow`、`add_supply`、`add_demand`、`add_edge`、`solve` を使います。指定流量 F の始点・終点間フローなら、始点に供給 F、終点に需要 F を置きます。下限がなく、元の辺費用も非負の場合は [ACL MinCostFlow](../../mincostflow.html) を利用できます。

以下は関連機能の参照先です。このページのAPIと前提が異なることがあります。 [標準最小費用流](../../mincostflow.html)

## 実行可能性の使用例

```nim
import atcoder/extra/graph/[mincostflow_lowerbound, mincostflow_generalized]
var f = initMinCostFlowLowerBound[int, int, GRAPHTYPE_POSITIVEEDGE](3)
f.add_edge(0, 1, 1, 1, 0)
f.add_edge(1, 2, 0, 1, 0)
f.build()
f.build()
doAssert f.can_flow(0, 2)
```

新しいグラフでsolveは一度です。費用の算出、可変辺の距離・ポテンシャルの整数幅は今回未修復です。入力と途中の需要は容量型に収めてください。正式性能は未測定です。
