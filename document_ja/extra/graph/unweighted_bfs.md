# 重みなし幅優先探索の距離

~~~nim
import atcoder/extra/graph/[graph_template, unweighted_bfs]

var graph = initGraph(4)
graph.addBiEdge(0, 1)
graph.addBiEdge(1, 2)
doAssert bfsDistances(graph, 0) == @[0, 1, 2, -1]
~~~

| API | 入力と結果 |
| --- | --- |
| GraphLike | vertexCountで連続した0-basedの頂点数を得る。 |
| UnweightedGraphLike | さらにneighbors(g,u)で隣接先の頂点番号をintとして列挙する。 |
| bfsDistances(graph, source) | 始点と列挙される頂点は0..<vertexCountの範囲。辺本数で測った距離の新しい列を返し、到達不能は−1。 |

Graph、seq[seq[int]]、構築済みStaticGraphのアダプタを備える。CSRや行列の参照ビューでも同じ二操作を定義できる。探索が終わるまで元の領域を生存させ、変更しない。探索側は変換用グラフや隣接列のコピーを作らない。距離列とキューの領域はO(V)。リスト・CSRはO(V+E)。行列は到達頂点R個それぞれの行でVセルを調べるためO(V+RV)。

同じ頂点と隣接の操作をDFSでも使える。Euler Tourには根付き木と順序の契約、Dijkstraには重み付き辺と重みの契約が別途必要。既存GraphC系とアルゴリズムは維持する。
