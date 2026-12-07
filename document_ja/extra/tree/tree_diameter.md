# 木の直径とパスの中央

非負重みの木で、距離が最大の頂点対とそのパスを2回のDFSで求めます。

## 最小例

```nim
import std/algorithm
import atcoder/extra/graph/graph_template
import atcoder/extra/tree/tree_diameter
var g = initGraph(4)
g.addBiEdge(0, 1, 2)
g.addBiEdge(1, 2, 3)
g.addBiEdge(1, 3, 1)
let answer = g.treeDiameter()
doAssert answer.len == 5
doAssert answer.path == @[2, 1, 0] or answer.path == @[0, 1, 2]
doAssert centroid(@[0, 1, 2, 3]) == @[1, 2]

```

## 契約と使い分け

`treeDiameter(g)`は`(len: 重み型, path: seq[頂点])`を返します。現在の実装は整数頂点0..N-1の隣接リストを用いる、非空・連結・無向の木を対象にしてください。自己ループ・多重辺・閉路は入れません。辺の重みは非負とし、距離の加算が型に収まる必要があります。複数の最大パスの選び方・向きは固定しません。

単一頂点は長さ0・1頂点のパスです。空グラフには呼べません。`fill`を使うため例は標準algorithmもimportします。再帰DFSなので深い木のstack使用量に注意してください。時間・補助領域はO(N)です。

同moduleの`centroid(path)`は、**非空の頂点列の中央1個または2個**を返す関数です。木の部分木サイズによる重心ではなく、重み付きパスの距離中央とも異なります。木全体の重心分解には[centroid_decomposition](centroid_decomposition.html)を使います。
