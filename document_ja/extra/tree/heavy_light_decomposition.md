# Heavy-Light Decomposition

> v0.5.3の構築には添字アクセスを持つ通常の隣接リストを使用してください。

## 何ができるか

木のパスを少数の連続区間に分割し、既存のSegment Tree等でパス集約・更新を行います。
分解そのものは値の更新や集約器を保持しません。

## 最小限の使用例

```nim
import atcoder/extra/graph/graph_template
import atcoder/extra/tree/heavy_light_decomposition
import atcoder/segtree
var g = initGraph(6)
for edge in [(0,1),(0,2),(1,3),(1,4),(2,5)]: g.addBiEdge(edge[0],edge[1])
let hld = g.initHeavyLightDecomposition()
let values = @[1,2,3,4,5,6]
var ordered = newSeq[int](g.len)
for v in 0 ..< g.len: ordered[hld.in_a[v]] = values[v]
proc plus(a,b:int):int = a+b
proc zero():int = 0
var segment = initSegTree[int](ordered,plus,zero)
proc rangeSum(l,r:int):int = segment.prod(l ..< r)
doAssert hld.query(3,5,0,rangeSum,plus) == 16

```

## 推奨API

| API | 意味 |
|---|---|
| `g.initHeavyLightDecomposition(s=0)` | 根sで分解。返り値の型は推論させる |
| `in_a[v]`, `out_a[v]` | 部分木の半開区間 `[in_a[v],out_a[v])` |
| `rev[i]`, `head[v]`, `par[v]` | 並べ替え位置から頂点、heavy pathの先頭、親 |
| `la(v,k)` | k本の辺を遡った祖先。0<=k<=深さ(v) |
| `lca(u,v)`, `dist(u,v)` | 最近共通祖先、辺数による距離 |
| `query(u,v,unit,q,combine,edge=false)` | q(l,r)で各半開区間を集約し結合 |
| `query(u,v,unit,q,f,s,edge=false)` | 途中の結合fと最後の結合sを指定する既存形 |
| `add(u,v,q,edge=false)` | 各半開区間にq(l,r)を呼ぶ |
| `get_heavy_path(g,u)` | heavy path先頭uからのheavy列と各頂点のlight child列 |

`sz`, `heavy_child`, `heavy_path`, `light_child` も公開されています。公開配列を直接変更すると
分解の不変条件が壊れます。戻り値の内部型名を明示する必要はありません。

## 仕様・前提条件・計算量

頂点が0..<Nの、非空で連結な木と有効な根を使います。構築後の辺変更には再構築が必要です。
閉路・非連結入力・根の範囲外は有効入力ではありません。構築は再帰DFSを使うため、
非常に深い木では実行環境のstack上限に注意してください。

構築O(N)、記憶領域O(N)、lca/laはO(log N)です。パスはO(log N)個の区間に分かれ、
query/addの費用は区間数と利用者callbackの費用の積です。各区間をSegment Treeで
O(log N)で処理すればパスあたりO(log² N)です。部分木は一つの半開区間です。

例のqueryは可換な和を使います。非可換な文字列連結等へ単に同じcombineを渡しても、
要求したu→v順序は自動保証されません。方向を持つ集約は、正逆両向きの情報や
既存f/sの結合規則を利用者が設計してください。

`edge=true` ではLCAの位置を除きます。辺の値は子頂点の位置へ置きます。
`dist` は辺数で、重み和ではありません。`get_heavy_path` は列を新しく構築し、
そのheavy path上の頂点と隣接辺数に応じた費用を使います。

## 応用・類似ライブラリとの使い分け

LCAだけなら[Doubling LCA](doubling_lowest_common_ancestor.html)、部分木だけなら
[Euler Tour](../graph/euler_tour.html)も選べます。[木ガイド](../../guide/trees.html)を参照してください。
HLDの `la(v,k)` とDoublingの `ancestor(v,h)` は第2引数の意味が異なります。

## 講座・練習問題・検証

[AAL Heavy-Light Decomposition](https://info.atcoder.jp/entry/algorithm_lectures/heavy_light_decomposition) ·
[Vertex Add Path Sum](https://judge.yosupo.jp/problem/vertex_add_path_sum)

`tests/documentation/tree_queries.nim` は36頂点対の独立な経路復元、和、callbackの頂点集合、
LCA/距離/祖先を照合します。既存 `tests/test_hld_heavy_path.nim` も保持します。
