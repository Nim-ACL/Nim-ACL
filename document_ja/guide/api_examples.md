# 既存APIで短く書く実例

> 最短路の例はNim 2.2系で使用してください。

> v0.5.3では、到達性の判定には距離を使い、到達不能な頂点に `path` を呼ばないでください。

このページは公開済みv0.5.3のAPIを扱います。版の範囲は[開発状態](development_status.html)、コンパイラごとの差は[互換性](version_compatibility.html)を参照してください。
新しい別名を追加する前に、既にある型推論・UFCS・結果オブジェクトを利用します。

## 行列累乗をベクトルへ適用する

ABC199 Fの「遷移行列をK回適用する」処理を小さな決定的な例にしたものです。元の解答は変更していません。

```nim
import atcoder/modint
import atcoder/extra/math/matrix
type Mint = modint1000000007
type MT = DynamicMatrixType(Mint)
var a = MT.init(2, 2)
for i in 0 ..< 2:
  for j in 0 ..< 2: a[i, j] = Mint(2).inv
let v = MT.initVector([1, 3])
let answer = (a ^ 5) * v
doAssert answer == MT.initVector([2, 2])
```

| 書き方 | 意味と費用 |
|---|---|
| `(a ^ k) * v` | 既存の行列累乗と行列・ベクトル積を組み合わせる |

`MatrixType` や `^=` を使う過去の解答は、この基準HEADのAPIと同一ではありません。
その歴史的差分を今回の回帰と混同せず、現在の `DynamicMatrixType` / `StaticMatrixType` と `^` を参照してください。
正方性・次元・代数構造の契約は[Matrix](../extra/math/matrix.html)を参照してください。

## 最短距離と経路を一度の探索で得る

ABC191 Eのように各始点から距離を使う処理を、経路も必要な場合へ拡張した例です。

```nim
import atcoder/extra/graph/[graph_template, dijkstra]
var g = initGraph(4)
g.addEdge(0, 1, 2)
g.addEdge(1, 2, 3)
g.addEdge(0, 2, 9)
var shortest = g.dijkstra(0)
doAssert shortest[2] == 5
doAssert shortest.path(2) == @[0, 1, 2]
```

距離は `shortest[v]`、到達可能性は有限距離かどうか、経路は `path(v)` で取得します。
`prev(v)` を辿って反転する定型処理は既存の `path` で省略できます。探索をやり直す必要はありません。
過去のtuple形式を想定した `g.dijkstra(s)[0]` は、現在は頂点0の距離を意味します。
無条件の置換や別名追加ではなく、解答が前提とする版を確認してください。
Dijkstraは非負の辺を扱います。負辺・負閉路には[最短路ガイド](shortest_paths.html)の選択肢を使います。

## FPSの必要な係数だけ求める

ABC179 Dのような区間遷移DPにも母関数を利用できますが、単純なDPが十分なら置き換える必要はありません。
以下は打切り次数の意味を確かめる小さな例です。

```nim
import atcoder/extra/math/fps
type Mint = modint998244353
let f = initFormalPowerSeries[Mint](@[1, -1, -1])
let coefficients = f.inv(8)
doAssert coefficients.len == 8
```

| 書き方 | 評価 |
|---|---|
| `f.inv(8)` | 必要な係数数を直接指定できる既存API。通常はこちらを優先 |
| `useFPS(Mint{x}, F, prec = 8)` の後で `(F(1) / F([1,-1,-1])).pre(8)` | 式として書けるが、`prec` はコンストラクタの既定長。演算全体を自動で8項へ打ち切る指定ではない |

係数数8は次数0から7までを意味します。`pre(n)` で結果を切り出すことと、演算そのものを必要な精度で行うことを区別してください。
有限体、定数項、指数、積分可能な次数等の条件は[FPS](../extra/math/formal_power_series.html)を参照してください。

## 区間指定と初期化

| 操作 | 既存の推奨表記 |
|---|---|
| Fenwickの一点加算・半開区間和 | `bit.add(i, x)` / `bit.sum(l ..< r)` |
| Segment Treeの一点代入・区間積 | `seg.set(i, x)` または `seg[i] = x` / `seg.prod(l ..< r)` |
| Lazy Segment Treeの区間作用 | `seg.apply(l ..< r, f)` |
| 型を決めた後の構築 | `Type.init(...)` と既存 `initXxx(...)` を用途に応じて選ぶ |

NimのSliceを使うUIを維持します。`l ..< r` は半開区間、`l .. r` は両端を含みます。
異なる代数条件を持つ2D構造まで同じ型へ統合したり、全モジュールへ同義の別名を増やしたりしません。
所有権、コピー、snapshotは[Itertools](../extra/other/itertools.html)等の個別契約を確認してください。
