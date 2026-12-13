# 最小費用流（費用スケーリング）

各頂点の供給量と需要量を満たす容量付きフローを、費用が最小になるように求めます。辺費用に負の整数を使えます。

## 最小例

```nim
import atcoder/extra/graph/mcf_costscaling

var g = initMCFCostScaling[int, int, 1, 20](3)
g.addSupply(0, 2)
g.addDemand(2, 2)
discard g.addEdge(0, 2, 2, 6)
let first = g.addEdge(0, 1, 2, -1)
let second = g.addEdge(1, 2, 2, 3)
doAssert g.solve() == 4
doAssert g.getEdge(first).flow == 2
doAssert g.getEdge(second).flow == 2
```

## APIと前提

`addSupply(v, amount)` と `addDemand(v, amount)` は頂点の純供給量を加減します。頂点は 0 始まりです。容量は非負。供給・需要の総量が釣り合い、入力容量で需要を満たせることを呼出側で保証します。`solve()` は費用を返すと同時に内部の残余容量を変更します。実行後は `getEdge(id).flow` で元の辺の流量を得られます。

費用の異なる型で合計したいときは `solveAs(RetCost)` を使います。辺費用を内部で V+1 倍して逆辺の費用も作るため、最終費用が表現できるだけでは不十分です。中間の費用・potential・流量も型の範囲に収めてください。スケーリング段階ごとに残余辺の走査と流量の調整を行うので、時間は費用の値域とフロー構造に依存し、残余の領域は O(V+E) です。

実行不可能の判定や辺の流量下限も必要なら、[最小費用B-flow](bflow.html) を選びます。単純な始点・終点と非負費用には [ACL MinCostFlow](../../mincostflow.html) が使えます。

初期化では表現可能な最初のεフェーズを直接選びます。容量、ポテンシャル、中間演算、費用が型に収まるという既存条件が適用されます。今回の修正は初期化が対象です。緩和・再ラベルの整数端点における桁あふれは引き続き保証範囲外です。
