# 強連結な向き付け

橋のない連結無向グラフの辺に向きをつけ、強連結な有向グラフを作ります。
実際の公開関数名は`strong_orienation`です。既存の綴りを維持しており、
importパスの`strong_orientation`とは異なります。

## 最小限の使用例

```nim
import atcoder/extra/graph/[graph_template, strong_orientation]
var g = initGraph(3)
let edges = @[initEdge(0, 1, 0), initEdge(1, 2, 1), initEdge(2, 0, 2)]
for edge in edges: g.addBiEdge(edge)
let direction = strong_orienation(g, edges)
doAssert direction.len == edges.len
```

## 推奨API

```nim
proc strong_orienation[G: Graph](g: G; es: Edges[G.T, G.U]): seq[int]
```

`es[i]`の向きを維持する場合は`1`、逆にする場合は`-1`を返します。
返り値の長さは`es.len`です。頂点は`0..<N`、グラフの辺の重み欄には
対応する`es`の0始まり辺番号を入れてください。通常は`initGraph(N)`の
整数重みグラフを使います。元の辺コストを入れるAPIではありません。

## 前提条件・境界・計算量

- 無向辺を`addBiEdge`で登録し、各辺番号と`es`を一致させます。多重辺・自己ループも辺番号で区別します。
- グラフ全体の強連結性を必要とする場合は、連結かつ橋がないことが必要です。必要なら既存LowLink等で確認します。
- 非連結グラフも成分ごとに処理しますが、全体が強連結になるわけではありません。空グラフの結果は空列です。
- 橋の有無や成功フラグは返しません。前提外のグラフに対して返った向きから、成功したと判断しないでください。
- 時間はO(N+M)、追加空間はO(N+M)。DFSは再帰を使うため、深いグラフでは実行環境のstack制限にも注意します。

## 応用例と使い分け

[ARC111D](https://atcoder.jp/contests/arc111/tasks/arc111_d)等で向き付けが必要になります。
橋や関節点の列挙だけなら[LowLink](lowlink.html)、既に有向なグラフの成分分解なら
[SCC](../../scc.html)を使います。グラフの入力・構築は[GraphTemplate](graph_template.html)を参照してください。

以前の説明にあった`strong_orientation(...)`という関数名とO(N)という表記は、
実際の公開名・辺数を含む計算量に合わせて修正しました。ライブラリ本体の改名や別名追加はしていません。
