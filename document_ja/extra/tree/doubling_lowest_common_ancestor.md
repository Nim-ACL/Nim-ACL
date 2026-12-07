# Doubling Lowest Common Ancestor

> 重み型を添字から推論できるGraphを使用してください。

## 何ができるか

木の最近共通祖先、指定深さの祖先、辺数による距離を求めます。

## 最小限の使用例

```nim
import atcoder/extra/graph/graph_template
import atcoder/extra/tree/doubling_lowest_common_ancestor
var g = initGraph(6)
for edge in [(0,1),(0,2),(1,3),(1,4),(2,5)]: g.addBiEdge(edge[0],edge[1])
let tree = g.initDoublingLowestCommonAncestor()
doAssert tree.lca(3,4) == 1
doAssert tree.dist(3,5) == 4
doAssert tree.ancestor(3,0) == 0 # absolute depth0: the root
doAssert tree.ancestor(3,1) == 1

```

## 推奨API

| API | 意味 |
|---|---|
| `g.initDoublingLowestCommonAncestor(r=0)` | 根rの倍増表を構築 |
| `ancestor(v,h)` | **絶対深さh**の祖先。h本遡る意味ではない |
| `lca(u,v)` | 最近共通祖先 |
| `dist(u,v)` | パスに含まれる辺数 |
| `dep[v]` | 構築時の根からの深さ |

`ancestor(v,h)` は0<=h<=dep[v]が必要です。k本遡るには
`tree.ancestor(v, tree.dep[v]-k)` を使います。既存名を削除・改名しません。

## 仕様・前提条件・計算量

0..<Nの整数頂点を持つ、非空で連結な木と有効な根を使います。
GraphTemplateや構築済みStaticGraph等、対応する隣接表現を指定します。
辺の変更や根の変更には再構築が必要です。閉路・非連結入力・不正な深さは契約外です。

構築O(N log N)、記憶領域O(N log N)、各queryはO(log N)です。
再帰DFSを使い、深い木では実行環境のstack上限が残ります。距離は重み和ではありません。
重み付き距離が必要なら根からの累積重みを別途保存してLCAと組み合わせます。

## 類似ライブラリとの使い分け

パスを区間データ構造へ渡すなら[HLD](heavy_light_decomposition.html)を選びます。
HLDの `la(v,k)` はk本遡る意味で、ここでの `ancestor(v,h)` と区別してください。
倍増版はAALの線形時間LCAと前処理計算量が異なります。

## 講座・練習問題・検証

[木ガイド](../../guide/trees.html) · [Library Checker LCA](https://judge.yosupo.jp/problem/lca) ·
[Jump on Tree](https://judge.yosupo.jp/problem/jump_on_tree)

`tests/documentation/tree_queries.nim` の36頂点対の経路・距離・祖先比較を使います。
古い下書きにあったGraphC限定signatureは、現在のgeneric G/型推論の実装に合わせて訂正しています。
