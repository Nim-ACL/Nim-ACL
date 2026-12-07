# 下限制約付き最小費用流（旧実装）

辺ごとの流量下限を持つ最小費用流の旧実装です。現在のソースは追跡されていない旧経路 `lib/graph/mincostflow_generalized` を参照します。この互換経路がないクリーンな環境では、公開パス `atcoder/extra/graph/mincostflow_lowerbound` からの import に失敗します。

頂点ごとに供給量・需要量を定め、下限と上限を満たす最小費用フローが必要なら、[最小費用B-flow](bflow.html) の `initBFlow`、`add_supply`、`add_demand`、`add_edge`、`solve` を使います。指定流量 F の始点・終点間フローなら、始点に供給 F、終点に需要 F を置きます。下限がなく、元の辺費用も非負の場合は [ACL MinCostFlow](../../mincostflow.html) を利用できます。

このページは旧URLを維持するための参照です。互換経路を追加しただけで、旧実装の全操作や計算量が検証されたことにはなりません。

以下は関連機能の参照先です。このページのAPIと前提が異なることがあります。 [標準最小費用流](../../mincostflow.html)
