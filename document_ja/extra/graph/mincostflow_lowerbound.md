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

can_flowの2つの形式は一時的な最大流グラフを使って容量と下限を判定します。端点を指定する形式では相異なる元グラフの頂点間の非負流量を判定します。可否判定に辺費用を使用せず、補助辺を公開グラフに保持しません。

## 最大流量と費用曲線

各辺eの上下限を0 ≤ l_e ≤ u_e、単位費用をc_eとします。実行可能流は l_e ≤ f_e ≤ u_e を満たし、端点以外で流量を保存します。費用は元の全辺の c_e·f_e の和です。下限に追加した量をx_eとすると f_e = l_e + x_e です。補助辺は集計から除きます。

相異なる元グラフの頂点s、tを指定した max_flow(s, t) は Option[(Cap, Cost)] を返します。実行可能な非負のs→t流量を最大にし、その流量での最小費用を返します。slope(s, t) は Option[seq[(Cap, Cost)]] を返します。各点は最小実行可能非負流量から最大流量までの費用曲線の折れ点で、その流量での最小費用を表します。隣接点間の限界費用は一定です。実行不能ならどちらもnoneです。

0→2の固定流量1の費用は4です。追加の1単位は0→1→2で費用2+3です。最大流は元の各辺に1単位を流すため、総費用は1·4 + 1·2 + 1·3 = 9です。固定流量1が費用曲線の最初の点になります。

```nim
import atcoder/extra/graph/[mincostflow_lowerbound, mincostflow_generalized]
import std/options

var graph = initMinCostFlowLowerBound[int, int, GRAPHTYPE_POSITIVEEDGE](3)
graph.add_edge(0, 2, 1, 1, 4)
graph.add_edge(0, 1, 0, 1, 2)
graph.add_edge(1, 2, 0, 1, 3)

doAssert graph.can_flow(0, 2)
doAssert graph.max_flow(0, 2).get == (2, 9)
doAssert graph.slope(0, 2).get == @[(1, 4), (2, 9)]
```

この例は既知の実流量から費用を照合します。このラッパーが返すのは総流量と費用、または費用曲線です。元の辺ごとの流量を取り出す公開操作はありません。今回の修復は固定下限と実行可能流の構築費用を含め、再最適化では有効な残余ポテンシャルを保ち、逆辺による取消しも費用の増減に反映します。

組込み符号付き整数では、事前の上界が許せばnative整数で処理します。費用を計算する段階で残余状態を変更する前に内部幅を選びます。広幅経路では経路演算にInt128、費用積和にInt256を使います。経路演算の上界と元の辺費用の積和の上界は別です。元の各辺の入力容量はCap、返す最終費用はCostの表現範囲内である必要があります。符号付き整数の検査経路では範囲外の返却費用をOverflowDefectで報告します。max_flowでは返す端点、slopeでは返す折れ点を検査します。

Nim 1.6.20、2.2.4、2.2.10で通常importと、検証対象のplain、embed、bundleを確認しています。確認範囲はこのflow APIです。正式性能は未測定です。

### 費用相の容量幅

容量・費用が組込み符号付き整数の場合、補助グラフの構築より先に内部容量幅を選びます。元の各辺の公開型は維持します。頂点残高、補助辺容量、需要合計には公開容量型を超える値が入り得ます。容量だけの可否判定は元の下限総和から容量幅を選び、費用演算を使いません。

元の上限総和をUとします。下限と補数変換の対象となる追加容量の寄与は合わせてU以下です。初期端点流量の寄与は下限総和以下なのでU以下です。各途中残高の絶対値と正残高の総和は2U以下です。符号付き64ビット容量を64ビット環境のintで索引する辺列では2Uは2^127未満です。補助辺とそこへ流す需要合計にも同じ内部容量幅を使います。

最大流量がCap.highを超えると追加1単位で検出してOverflowDefectを返します。最大値がちょうどCap.highの場合は返せます。費用の範囲は別に検査します。旧buildは需要辺を公開容量型で格納するため、元の各残高と需要合計が引き続きCapに収まる必要があります。内部需要がこれを超えるグラフはcan_flow、max_flow、slopeを直接呼び出せます。
