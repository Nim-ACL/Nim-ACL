# MaxFlow

[最大フロー問題](https://ja.wikipedia.org/wiki/%E6%9C%80%E5%A4%A7%E3%83%95%E3%83%AD%E3%83%BC%E5%95%8F%E9%A1%8C) を解くライブラリです。

## 最小実行例

```nim
import atcoder/maxflow
var graph = init_mf_graph[int](4)
let first = graph.add_edge(0, 1, 3)
graph.add_edge(0, 2, 2)
graph.add_edge(1, 3, 2)
graph.add_edge(2, 3, 4)
graph.add_edge(1, 2, 1)
doAssert graph.flow(0, 3, 2) == 2
doAssert graph.flow(0, 3) == 3  # additional flow
let edge = graph.get_edge(first)
doAssert edge.src == 0 and edge.dst == 1
doAssert edge.cap == 3 and edge.flow == 3
doAssert graph.edges().len == 5
doAssert graph.min_cut(0) == @[true, false, false, false]
```

## コンストラクタ

```nim
var graph = init_mf_graph[Cap](n)
```

`n` 頂点 $0$ 辺のグラフを作る。`Cap`は容量の型。

**@{keyword.constraints}**

- $0 \leq n \leq 10^8$
- `Cap` はNimの `int` や `int64` などの整数型。組込みの `ll` 別名はない。

**@{keyword.complexity}**

- $O(n)$

## add_edge

```nim
graph.add_edge(src:int, dst:int, cap:Cap):int
```

`src`から`dst`へ最大容量`cap`、流量 $0$ の辺を追加し、何番目に追加された辺かを返す。

**@{keyword.constraints}**

- $0 \leq \mathrm{from}, \mathrm{to} \lt n$
- $0 \leq \mathrm{cap}$

**@{keyword.complexity}**

- ならし $O(1)$

## flow

```nim
(1) graph.flow(s:int, t:int):Cap
(2) graph.flow(s:int, t:int, flow_limit:Cap):Cap
```

- (1) 頂点 $s$ から $t$ へ流せる限り流し、流せた量を返す。
- (2) 頂点 $s$ から $t$ へ流量 $flow_limit$ に達するまで流せる限り流し、流せた量を返す。
- 複数回呼ぶことも可能で、その時の挙動は [Appendix](./appendix.html) を参照してください。

**@{keyword.constraints}**

- $s \neq t$
- 帰り値が `Cap` に収まる

**@{keyword.complexity}**

$m$ を追加された辺数として

- $O(\min(n^{\frac{2}{3}}m, m^{\frac{3}{2}}))$ (辺の容量がすべて $1$ の時)
- $O(n^2 m)$

## min_cut

```nim
graph.min_cut(s:int):seq[bool]
```

長さ $n$ のvectorを返す。$i$ 番目の要素には、頂点 $s$ から $i$ へ残余グラフで到達可能なとき、またその時のみ `true` を返す。`flow(s, t)`をflow_limitなしでちょうど一回呼んだ後に呼ぶと、返り値は $s$, $t$ 間のmincutに対応します。詳細な挙動は [Appendix](./appendix.html) を参照してください。

**@{keyword.complexity}**

$m$ を追加された辺数として

- $O(n + m)$

## get_edge / edges

```nim
MFEdge[Cap]  # 公開フィールド src, dst: int; cap, flow: Cap

(1) graph.get_edge(i:int):MFEdge[Cap]
(2) graph.edges():seq[MFEdge[Cap]]
```

- 今の内部の辺の状態を返す
- 辺の順番はadd_edgeで追加された順番と同一

**@{keyword.constraints}**

**@{keyword.complexity}**

$m$ を追加された辺数として

- (1): $O(1)$
- (2): $O(m)$

## change_edge

```nim
graph.change_edge(i, new_cap, new_flow)
```

$i$ 番目に変更された辺の容量、流量を`new_cap`, `new_flow`に変更する。他の辺の容量、流量は変更しない。詳細は [Appendix](./appendix.html) を参照してください

**@{keyword.constraints}**

- $0 \leq \mathrm{newflow} \leq \mathrm{newcap}$

**@{keyword.complexity}**

- $O(1)$

## @{keyword.examples}

@{example.maxflow_practice}

## Nimでの契約と使い分け

APIのシグネチャは説明用で、最小実行例はそのままコンパイルできるコードです。既存の `initMaxFlow[Cap](n)` も使えます。辺番号は追加順の0始まりで、多重辺と自己ループも区別します。`flow` は残余容量を変更し、今回**追加した流量**を返します。同じ始点・終点への反復呼出しが可能です。有効な頂点、異なる始点と終点、非負の容量・上限が前提で、全中間値と合計流量がCapに収まる必要があります。構築はO(n)、保持領域はO(n+m)、flowの作業配列はO(n)で、再帰DFSは深さO(n)になり得ます。

`change_edge` は `0 <= new_flow <= new_cap` を検査し、1本の正逆辺を更新します。他の頂点の流量保存則まで直す操作ではありません。再計算する際は実行可能なフローを保ってください。`min_cut` は常に残余グラフの到達可能性を返し、同じ始点・終点の最大流を流し切った場合に最小カットの証明になります。費用がある場合は下の最小費用流、無向の連結判定だけなら[DSU](./dsu.html)を選びます。
