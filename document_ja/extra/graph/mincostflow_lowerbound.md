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

費用を返す操作は新しいグラフに対して一度行います。現行の費用経路では、固定流量1・単価4の辺と単位流量を費用2+3で通せる別経路の例で、期待値 (2, 9) に対して (2, 5) を返す制約が残ります。費用の算出、可変辺の距離・ポテンシャルの整数幅は今回未修復です。入力と途中の需要は容量型に収めてください。正式性能は未測定です。

2つのcan_flowは一時的な最大流グラフで下限と容量だけを判定します。辺の費用を計算に使わず、判定後に補助辺を保持しません。始点・終点を指定する形式は非負の流量を判定します。相異なる有効な元グラフの頂点を指定してください。費用を返す演算は従来の費用計算と整数幅条件を維持します。

可否判定の最大流呼出しはグラフ型で解決します。通常import、plain、embed、bundleで同じ最大流実装を使います。
