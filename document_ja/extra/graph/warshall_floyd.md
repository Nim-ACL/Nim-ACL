# Warshall–Floyd法

距離行列から全頂点対の最短距離を求めます。小さいグラフや密なグラフに適します。

## 最小例

```nim
import atcoder/extra/graph/warshall_floyd
import atcoder/extra/other/inf
let unreachable = int.inf
let matrix = @[@[0, 3, 10], @[unreachable, 0, 4], @[unreachable, unreachable, 0]]
let d = warshallFloyd(matrix)
doAssert d[0, 2] == 7
doAssert d.path(0, 2) == @[0, 1, 2]
doAssert d[2, 0] == unreachable
doAssert matrix[0][2] == 10

```

## 初期化とAPI

`warshallFloyd(dist)`はN×Nのseqを受け取ります。対角を0、辺のない位置を**重み型の`T.inf`**にしてください。任意の大きな値を代用すると、到達不能をスキップする判定に一致しません。多重辺は呼出側で最小重みにまとめます。

`d[s,t]`または`d[s][t]`で距離、`d.path(s,t)`で頂点列を取得します。到達不能でpathを呼ぶと旧実装は`@[s,t]`を返すので、先に距離を判定してください。対角で中継点がない場合のpathは`@[s,s]`です。負閉路がある場合は最短路として解釈できず、再帰pathの停止も保証しません。必要なら`d[v,v] < 0`で検出し、影響を受ける組を呼出側で扱います。

負辺は利用できますが、加算する有限距離は型に収まり、番兵より小さい必要があります。空行列は空の結果で、有効な添字はありません。時間O(N³)、距離と中継点にO(N²)領域。正常な単純経路の復元は出力長に比例します。

単一始点や疎なグラフは[Dijkstra / Bellman–Ford](../../guide/shortest_paths.html)を検討してください。
