# 木の重心分解

木を重心で再帰的に分割し、元の頂点IDを使う重心木を構築します。

## 最小例

```nim
import atcoder/extra/graph/graph_template
import atcoder/extra/tree/centroid_decomposition
var g = initGraph(3)
g.addBiEdge(0, 1)
g.addBiEdge(1, 2)
let (root, tree) = centroidDecomposition(g)
doAssert root == 1
doAssert tree.len == 3
doAssert tree[root].len == 2

```

`centroidDecomposition(g, root=0)`は`(重心木の根, 重心木)`を返します。返る木の辺は双方向です。parent配列・祖先距離・頂点対の答えまで自動で構築するAPIではありません。必要な情報は返る木を根付けして求めます。

入力は整数頂点0..N-1の、非空・連結・無向の木としてください。rootは探索開始点で、出力の重心そのものを指定する引数ではありません。辺の重みは重心の選択に使いません。頂点数で各成分が半分以下になる分解です。自己ループ、多重辺、閉路、forestの未訪問成分は対象外です。

O(N log N)時間・O(N)補助領域で、分解木の深さはO(log N)。内部の部分木サイズDFSは再帰で最悪O(N)深さになるので、分解木が浅いこととstack安全性は別です。パス集約ならHLD、距離の祖先照会ならLCAも検討してください。`tree_diameter.centroid(path)`は列の中央を求める別処理です。
