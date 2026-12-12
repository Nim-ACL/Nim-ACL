# LiChaoTree

`LiChaoTree` は、一次関数を追加し、指定した座標での最小値を求める data structure です。

この実装は座標圧縮型です。query で使う `x` 座標列を最初に渡します。

## import

~~~nim
import atcoder/extra/structure/li_chao_tree
~~~

## 型

~~~nim
type Line[T]
type LiChaoTree[T]
~~~

## コンストラクタ

~~~nim
proc initLine[T](a, b: T): Line[T]
proc initLiChaoTree[T](xs: seq[T], inf_val: T): LiChaoTree[T]
~~~

- `initLine(a, b)` は直線 `f(x) = ax + b` を返します。
- `initLiChaoTree(xs, inf_val)` は query で使う座標列 `xs` を持つ Li Chao Tree を作ります。

## 操作

~~~nim
proc update[T](cht: var LiChaoTree[T], a, b: T)
proc update[T](cht: var LiChaoTree[T], a, b: T, r: Slice[int])
proc query[T](cht: LiChaoTree[T], k: int): T
~~~

- `update(a, b)` は直線 `f(x) = ax + b` を全体に追加します。
- `update(a, b, r)` は直線を index 区間 `r` にだけ追加します。
- `query(k)` は `xs[k]` における最小値を返します。

## 使用例

<!-- nim-line-numbers -->
~~~nim
import atcoder/extra/structure/li_chao_tree

const INF = int.high div 4

var cht = initLiChaoTree[int](@[0, 1, 2, 3, 4, 5], INF)

cht.update(2, 3)    # 2x + 3
cht.update(-1, 10)  # -x + 10
cht.update(0, 7)    # 7

doAssert cht.query(0) == 3
doAssert cht.query(5) == 5
~~~

区間追加もできます。

<!-- nim-line-numbers -->
~~~nim
import atcoder/extra/structure/li_chao_tree

const INF = int.high div 4
var cht = initLiChaoTree[int](@[0, 1, 2, 3, 4, 5], INF)

cht.update(0, 100)
cht.update(0, 1, 2 .. 4)

doAssert cht.query(1) == 100
doAssert cht.query(2) == 1
doAssert cht.query(4) == 1
~~~

## 制約

- この実装は最小値用です。
- `query(k)` は昇順かつ重複を除いた座標列の `k` 番目を参照します。空の座標列でも初期化できます。直線・線分を追加しても状態は変わらず、有効な取得添字はありません。
- 閉区間更新の上端には `high(int)` を指定できます。木の添字範囲に制限してから半開区間に変換します。整数座標の補完でも `high(T)` を扱えます。
- `inf_val` は取得したい値より大きくしてください。整数の評価と比較は拡幅して行います。`Line.get` と `query` は最終結果が `T` の範囲外の場合に `OverflowDefect` を発生させます。releaseも同じです。採用されない直線の範囲外評価は取得を妨げません。
- 任意の座標値を直接渡すのではなく、あらかじめ座標を与えておく必要があります。

## 計算量

座標数を `n` とすると、

- 直線追加: `O(log n)`
- 区間直線追加: `O(log^2 n)`
- query: `O(log n)`

です。
