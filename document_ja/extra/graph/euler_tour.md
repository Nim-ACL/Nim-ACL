# Euler Tour

`EulerTour` は、木をDFSし、各subtreeをpreorder上の連続区間へ変換するutilityです。

頂点 `v` のsubtreeは半開区間 `[tin[v], tout[v])` に対応します。この区間をFenwick TreeやSegment Treeへ渡すことで、subtree queryを通常の区間queryへ変換できます。

## 対応するグラフ形式

標準的な形式として、sequence-backedなNim-ACL `Graph` に対応します。

軽量な隣接リスト `seq[seq[int]]` も同じ `initEulerTour` へ渡せます。両形式は同じDFS実装を利用し、構築後の `EulerTour` は入力graphを保持しません。

## import

~~~nim
import atcoder/extra/graph/graph_template
import atcoder/extra/graph/euler_tour
~~~

## DFSの順序と部分木区間

以下の木で、隣接項目を例の追加順に読むと、頂点1の部分木は
先行順で添字1から3までを占めます。隣接項目の順序が変われば、別の正しいDFS順序になります。`tout[1] = 4` は含みません。

```text
    0
   / \
  1   2          order: 0 1 3 4 2
 / \             index: 0 1 2 3 4
3   4                   [1, 4) => 1 3 4
```

| 頂点 | tin | tout | first |
| --- | ---: | ---: | ---: |
| 0 | 0 | 5 | 0 |
| 1 | 1 | 4 | 1 |
| 2 | 4 | 5 | 7 |
| 3 | 2 | 3 | 2 |
| 4 | 3 | 4 | 4 |

`walk = @[0, 1, 3, 1, 4, 1, 0, 2, 0]` は親へ戻るたびに親を含みます。
`first[v]` はこの列での最初の添字、`tin[v]` と `tout[v]` は
`order` の境界です。

### 型・引数・戻り値

| 呼出し | 入力と結果 | 時間・追加空間 |
| --- | --- | --- |
| `initEulerTour(graph: G, root: int = 0): EulerTour` | rootは0-basedの頂点。Gには添字付きの隣接行が必要。行の`len`と添字アクセス、項目の整数IDまたは`int`に変換できる`dst` / `to`を利用。入力を変更せずグラフも保持しない。 | O(n) / O(n)（行アクセスO(1)の木） |
| `len(tour: EulerTour): int` | 頂点数を返す。 | O(1) / O(1) |
| `subtreeRange(tour: EulerTour, vertex: int): tuple[l, r: int]` | vertexの部分木に対応する `order[l..<r]` の半開区間。 | O(1) / O(1) |
| `subtreeSize(tour: EulerTour, vertex: int): int` | vertexを含む部分木の頂点数。 | O(1) / O(1) |
| `subtreeVertices(tour: EulerTour, vertex: int): seq[int]` | 対応する頂点を先行順の新しい列として返す。 | O(k) / O(k)（kは部分木サイズ） |
| `isAncestor(tour: EulerTour, ancestor, descendant: int): bool` | 同じ頂点を含め、ancestorの部分木にdescendantがあれば真。 | O(1) / O(1) |
| `vertexAt(tour: EulerTour, preorderIndex: int): int` | 0-basedの先行順位置での頂点番号。 | O(1) / O(1) |

`parent[root] = root`、`depth[root] = 0` です。頂点IDと
先行順位置はどちらも `0 ..< n`。空グラフ・閉路・非連結グラフは
対象外です。入力前提の検査には `doAssert` が使われます。

## API

~~~nim
proc initEulerTour*[G](
  graph: G,
  root: int = 0
): EulerTour

proc subtreeRange(
  tour: EulerTour,
  vertex: int
): tuple[l, r: int]

proc subtreeSize(
  tour: EulerTour,
  vertex: int
): int

proc subtreeVertices(
  tour: EulerTour,
  vertex: int
): seq[int]

proc isAncestor(
  tour: EulerTour,
  ancestor, descendant: int
): bool
~~~

## 使用例：Nim-ACL Graph

<!-- nim-line-numbers -->
~~~nim
import atcoder/extra/graph/graph_template
import atcoder/extra/graph/euler_tour

var graph = initGraph(5)

graph.addBiEdge(0, 1)
graph.addBiEdge(0, 2)
graph.addBiEdge(1, 3)
graph.addBiEdge(1, 4)

let tour = initEulerTour(graph)

doAssert tour.subtreeSize(1) == 3

let interval = tour.subtreeRange(1)

doAssert interval.r - interval.l == 3
~~~

## 使用例：軽量な隣接リスト

<!-- nim-line-numbers -->
~~~nim
import atcoder/extra/graph/euler_tour

var graph = newSeq[seq[int]](5)

proc addEdge(u, v: int) =
  graph[u].add v
  graph[v].add u

addEdge(0, 1)
addEdge(0, 2)
addEdge(1, 3)
addEdge(1, 4)

let tour = initEulerTour(graph)

doAssert tour.subtreeSize(1) == 3
~~~

## 計算量

頂点数を `n` とすると、

- 構築：`O(n)`
- subtree interval：`O(1)`
- ancestor判定：`O(1)`
- subtree頂点列挙：`O(subtree size)`
- memory：`O(n)`

## 注意

- 入力は連結な無向木である必要があります。
- 頂点番号は `0 ..< n` の連続した非負整数とします。
- Nim-ACL Graphはsequence-backedな隣接リストを対象とします。
- subtree区間は半開区間 `[tin[v], tout[v])` です。

## 関連資料

- [AtCoder Algorithm Lectures: オイラーツアーテクニック](https://info.atcoder.jp/entry/algorithm_lectures/euler_tour_technique)
- [Heavy-Light Decomposition](../tree/heavy_light_decomposition.html)
- [AC Library: Fenwick Tree](https://atcoder.github.io/ac-library/production/document_ja/fenwicktree.html)
- [AC Library: Segment Tree](https://atcoder.github.io/ac-library/production/document_ja/segtree.html)
