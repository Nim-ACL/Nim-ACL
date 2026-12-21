# 補グラフの幅優先探索

`complementBfsDistances(graph, source)` は隣接リストに含まれない異なる頂点間の有向辺を使い、始点からの最短辺数を返します。無向グラフの辺は両方向に記録します。到達不能の距離は −1 です。頂点番号と始点は `0..<graph.len` の範囲が必要です。重複辺と自己ループは結果に影響しません。

探索した頂点について、元の隣接辺で結ばれた未訪問頂点を残し、それ以外をキューに入れます。残った頂点の走査は入力辺に対応し、キューへ移す走査は各頂点に一度だけです。時間は O(V + E)、補助領域は O(V) です。E は入力した隣接リストの要素数です。

```nim
import atcoder/extra/graph/complement_bfs

let excluded = @[@[1], @[0], newSeq[int]()]
doAssert complementBfsDistances(excluded, 0) == @[0, 2, 1]
```
