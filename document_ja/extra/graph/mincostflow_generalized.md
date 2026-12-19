# 負辺を扱う最小費用流

始点から終点へ容量の範囲でフローを流し、流せた量に対する最小費用を求めます。初期ポテンシャルの求め方を、辺費用やグラフの種類に合わせて指定します。

## 負費用を持つDAGの最小例

```nim
import atcoder/extra/graph/mincostflow_generalized

var g = initMCFGraph[int, int, GRAPHTYPE_DAG](3)
g.add_edge(0, 1, 2, -3)
g.add_edge(1, 2, 2, 1)
g.add_edge(0, 2, 1, 4)
let (amount, cost) = g.flow(0, 2, 3)
doAssert (amount, cost) == (3, 0)
```

## APIと制約

`initMCFGraph[Cap, Cost, Mode](n)` で初期化し、`add_edge(u, v, cap, cost)` で辺を追加します。頂点は 0 始まり、始点と終点は異なり、容量と流量上限は非負です。`flow(s, t, limit)` は `(cap, cost)` を返します。流せた量が limit 未満なら、指定量には届いていません。

- `GRAPHTYPE_POSITIVEEDGE` は元の辺費用が非負のとき。
- `GRAPHTYPE_DAG` は入力が有向非巡回グラフのとき。負費用を許します。
- `GRAPHTYPE_GENERAL` は Bellman–Ford 型の初期化を使います。初期緩和では容量 0 の辺を除きます。フローを流せる辺に負閉路がないグラフに使用します。

`flow` と `slope` は残余フローを変更します。別の質問を解くときは新しいグラフを作るか `reset()` で流量を消して始めます。距離・ポテンシャル・費用の積和が整数型に収まる必要があります。残余辺の領域は O(V+E) です。時間は最短増加路の反復回数に依存します。DAG の初期化は O(V+E)、GENERAL の初期化は O(VE) です。

容量と保存済み流量がともに0の辺は、使用可能な残余辺を持ちません。この残余表現を構築するために費用を符号反転する必要はありません。残余容量が生じ得る辺では、逆辺の費用が費用型で表現可能であることが必要です。 後で容量を更新した場合は、元の辺費用から残余グラフを構築します。下限制約付きの辺では追加容量が0でも固定流量が正の場合があります。その固定費用の集計は別の課題です。

### 現行の slope の制限

最初の増加路の単位費用が −1 のとき、現行版は原点 `(0, 0)` を取り除きます。容量1、費用−1の辺を1本だけ張ったDAGでは、`slope(0, 1, 1)` が `@[(1, -1)]` 相当を返します。先頭を原点と仮定しないでください。流量と最終費用だけが必要なら `flow` を使います。

非負費用だけなら [ACL MinCostFlow](../../mincostflow.html)、各頂点の供給・需要や辺の流量下限が必要なら [最小費用B-flow](bflow.html) を使います。

## 辺の容量と費用の更新

`set_edge(id, cap, cost)` は辺の容量と費用を更新し、端点と保存された流量を維持します。フローを流した後に最初から解き直す場合は `reset()` を使用します。容量と費用は非負とし、流量を保持する場合は新しい容量内に収めます。

```nim
import atcoder/extra/graph/mincostflow_generalized

var g = initMCFGraph[int, int, GRAPHTYPE_POSITIVEEDGE](2)
let id = g.add_edge(0, 1, 1, 4)
g.set_edge(id, 3, 2)
doAssert g.flow(0, 1) == (3, 6)
g.reset()
doAssert g.get_edge(id).flow == 0
```

到達可能性は距離とは別に保持するため、Cost.highも有限距離になり得ます。被約距離や総費用の整数幅条件は維持します。距離型を超える経路にしか到達できない場合は、未到達と区別してOverflowDefectを報告します。
