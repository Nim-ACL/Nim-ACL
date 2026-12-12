# MinCostFlow

[Minimum-cost flow problem](https://en.wikipedia.org/wiki/Minimum-cost_flow_problem)を扱うライブラリです。

## 最小実行例

```nim
import atcoder/mincostflow
var graph = initMCFGraph[int, int](3)
let first = graph.add_edge(0, 1, 2, 1)
discard graph.add_edge(1, 2, 2, 2)
let (amount, cost) = graph.flow(0, 2, 2)
doAssert (amount,cost) == (2,6)
doAssert graph.get_edge(first).flow == 2
```

### 表現可能な最大距離

到達可能な最短距離は `high(Cost)` になり得ます。この例では元の辺の費用を非負とし、総費用が型の範囲に収まるよう流量を1にしています。残余グラフの逆辺の費用は負になり得ます。被約費用、ポテンシャル、積、累積費用は選択した `Cost` に収まる必要があります。同じグラフを解き直す前に `reset()` を呼び出します。

```nim
import atcoder/mincostflow
var graph = initMCFGraph[int, int](3)
discard graph.add_edge(0, 1, 1, high(int) - 1)
discard graph.add_edge(1, 2, 1, 1)
doAssert graph.slope(0, 2, 1) == @[(0, 0), (1, high(int))]
graph.reset()
doAssert graph.flow(0, 2, 1) == (1, high(int))
```

## コンストラクタ

```nim
var graph = initMCFGraph[Cap, Cost](n)
```

$n$ 頂点 $0$ 辺のグラフを作る。`Cap`は容量の型、`Cost`はコストの型

**@{keyword.constraints}**

- $0 \leq n \leq 10^8$
- Capは整数型、Costは符号付き整数型（例: Nimのint/int64）。組込みのll別名はありません。

**@{keyword.complexity}**

- このコンストラクタはnと空の辺列だけを保持するためO(1)。flow/slopeで残余グラフを作るときはO(n+m)。

## add_edge

```nim
graph.add_edge(src:int, dst:int, cap:Cap, cost:Cost):int
```

`src`から`dst`へ最大容量`cap`, コスト`cost`の辺を追加する。何番目に追加された辺かを返す。

**@{keyword.constraints}**

- $0 \leq \mathrm{from}, \mathrm{to} \lt n$
- $0 \leq \mathrm{cap}, \mathrm{cost}$

**@{keyword.complexity}**

- ならし $O(1)$

## flow

```nim
(1) graph.flow(s:int, t:int):(Cap, Cost)
(2) graph.flow(s:int, t:int, flow_limit:Cap):(Cap, Cost)
```

$s$ から $t$ へ流せるだけ流し、その流量とコストを返す。

- (1) sからtへ流せるだけ流す
- (2) sからtへ流量`flow_limit`まで流せるだけ流す

**@{keyword.constraints}**

- `slope`と同じ

**@{keyword.complexity}**

- `slope`と同じ

## slope

```nim
graph.slope(s:int, t:int):seq[(Cap, Cost)]
graph.slope(s:int, t:int, flow_limit:Cap):seq[(Cap, Cost)]
```

帰り値に流量とコストの関係の折れ線が入る。全ての $x$ について、流量 $x$ の時の最小コストを $g(x)$ とすると、$(x, g(x))$ は帰り値を折れ線として見たものに含まれる。

- 帰り値の最初の要素は $(0, 0)$
- 返却tupleの `cap` は狭義単調増加、`cost` は広義単調増加（零費用の区間では同じ値になり得る）
- 3点が同一線上にあることはない
- (1) 帰り値の最後の要素は最大流量 $x$ として $(x, g(x))$
- (2) 帰り値の最後の要素は $y = \min(x, \mathrm{flow\\_limit})$ として $(y, g(y))$

**@{keyword.constraints}**

辺のコストの最大を $x$ として

- $s \neq t$
- flowが残る状態で `slope` / `flow` を反復しない。新しく解く前に `reset()` する
- `s`から`t`へ流したフローの流量が `Cap` に収まる。
- 流したフローのコストの総和が `Cost` に収まる。
- (Cost : `int`): $0 \leq nx \leq 2 \times 10^9 + 1000$
- (Cost : `ll`): $0 \leq nx \leq 8 \times 10^{18} + 1000$

**@{keyword.complexity}**

$F$を流量、$m$を追加した辺の本数として

- $O(F (n + m) \log n)$

## edges

```nim
MCFEdge[Cap, Cost]  # 公開フィールド src, dst; cap, flow; cost
graph.get_edge(i): MCFEdge[Cap, Cost]
graph.edges(): seq[MCFEdge[Cap, Cost]]
```

- 今の内部の辺の状態を返す
- 辺の順番はadd_edgeで追加された順番と同一

$m$ を追加された辺数として

**@{keyword.constraints}**

- (1): $0 \leq i \lt m$

**@{keyword.complexity}**

- (1): $O(1)$
- (2): $O(m)$

## 既存グラフの容量と費用

v0.5.3では既存辺の容量・費用を書き換える経路には既知の制約があります。値を変更する場合はグラフを再構築してください。
