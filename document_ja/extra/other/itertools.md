# Itertools・全探索の選び方

`import atcoder/extra/other/itertools`だけで順列・組合せ・直積を遅延列挙できます。
`chaemon_header`からも利用できます。従来のAPIはそのまま使えます。

| 目的 | API / 書き方 | 選び方 |
|---|---|---|
| 全順列 / r個の順列 | `permutations(pool)` / `permutations(pool, r)` | 入力**位置**を区別。比較演算不要 |
| r個の組合せ | `combinations(pool, r)` | 入力位置の昇順 |
| 同じ候補からk回選ぶ | `product(pool, k)` / `cartesianPower(pool, k)` | 右端が最速 |
| 整数・char・enumの範囲のk乗 | `(lo .. hi) ^ k` | 構築時に範囲を全て保存。巨大範囲は避ける |
| 座標ごとに異なる候補 | `cartesianProduct(pools)` | `openArray[seq[T]]`。全結果を一括生成しない |
| maskの部分集合 | `subsets(mask)` | 空集合を含み、set bitの小さい順の二進カウンタ |
| bit位置列の部分集合 | `subsets(positions)` | **位置は重複なし・0以上・型のbit幅未満**。指定位置順にカウンタを進める |
| 値で重複除去した全順列 | ソート後に`std/algorithm.nextPermutation` | 値の比較が必要。空入力の1件も処理 |
| 隣り合う2要素 | `for i in 1 ..< a.len`で`a[i-1], a[i]` | 中間seq不要 |
| 逐次累積 | 変数を更新する`for`、または既存の`CumulativeSum` | `sequtils.foldl`は最終集計で、全prefix列ではない |
| 同値が続く区間の値・長さ | `runLengthEncode(a)` | `extra/algorithm/run_length_encoding`。Python groupbyのsubiteratorとは異なる |

重複を許す組合せ、汎用groupBy、pairwise等の別名は追加していません。
`combinations([1,1,2], 2)`は`[1,1], [1,2], [1,2]`の3件です。
`permutations([1,1,2])`は6件、ソート＋`nextPermutation`は値の異なる3件です。
bit位置の重複を渡す`subsets([1,1])`は既知の未解決契約で停止しません。
正規化や拒否を追加する修正は未採用です。整数maskか一意な位置列を使ってください。

## permutations

入力位置を区別して列挙します。値を重複除去する distinctPermutations 相当の処理には、ソートしてから nextPermutation を使えます。

## combinations

選んだ位置が昇順になる組を列挙します。

## product

同じpoolから指定回数選びます。std/algorithm.product は各poolの全直積をまとめて返す標準APIです。

## cartesianProduct

座標ごとに異なるpoolを使い、右端の座標から先に進めます。

## Cartesian power

範囲から5回選ぶ場合は (0 .. 3) ^ 5 と書けます。範囲の両端を含みます。

## 使用例

<!-- ITERTOOLS_EXAMPLES -->
```nim
import atcoder/extra/other/itertools
var count = 0
for route in permutations([1, 2, 3]):
  doAssert route.len == 3
  count.inc
doAssert count == 6
```

```nim
import atcoder/extra/other/itertools
var total = 0
for pair in combinations([10, 20, 30], 2):
  total += pair[0] + pair[1]
doAssert total == 120
```

```nim
import atcoder/extra/other/itertools
var count = 0
for switches in (0 .. 1) ^ 3:
  doAssert switches.len == 3
  count.inc
doAssert count == 8
var choices: seq[seq[string]]
for choice in cartesianProduct([@["A", "B"], @["X"]]):
  choices.add(choice)
doAssert choices == @[@["A", "X"], @["B", "X"]]
```

```nim
import atcoder/extra/bit/bitmask
var masks: seq[int]
for mask in subsets(0b101): masks.add(mask)
doAssert masks == @[0, 1, 4, 5]
```

```nim
import std/algorithm
var word = @['a', 'a', 'b']
var count = 0
while true:
  count.inc
  if not word.nextPermutation: break
doAssert count == 3
let values = [2, 3, 4]
var adjacentSum = 0
for i in 1 ..< values.len:
  adjacentSum += values[i - 1] * values[i]
doAssert adjacentSum == 18
```

<!-- ITERTOOLS_EXAMPLES -->

## 境界条件と所有権

- `r = 0`、`repeat = 0`、poolが0個の直積は空列を1件返します。
- `r < 0`、`r > pool.len`、`repeat < 0`は0件です。負値で例外になるPythonとは異なります。
- 正のrepeatで空poolがあれば0件です。現在はrepeat個の内部pool領域を確保するため、巨大repeatは避けてください。
- Sliceは終端を含みます。v0.5.3の `int.high` 終端を避けるには、要素が少ない場合に `product([int.high - 1, int.high], 1)` を使えます。
- yieldされたseqは別々に保持・変更できます。要素はNim通常の代入でコピーします。
  `ref`要素の指すオブジェクトは共有し、deep copyは行いません。
- `product`は列挙開始時、`CartesianPower`は構築時にpoolを保存します。
  `permutations`・`combinations`・`cartesianProduct`の列挙中に元poolを変更しないでください。

## 遅延評価

- 任意の位置で`break`できます。全結果は保持しません。`CartesianPower`は再反復できます。
- 空入力の型が推論できない場合は`let empty: seq[int] = @[]`のように指定します。

## 計算量

n=pool長、r=選択数、d=次元数です。出力seqを毎回構築する費用を含みます。
要素代入をO(1)とした上界であり、重い値型のコピー費用は別途必要です。

| API | 初期化 | 1件 / 遷移の最悪時間 | 補助領域（結果全体を除く） |
|---|---:|---:|---:|
| permutations | O(n+r) | O(n+r)（indices回転を含む） | O(n+r) |
| combinations | O(r) | O(r) | O(r) |
| product | O(nd+n+d) | O(d) | O(nd+n+d) |
| cartesianProduct | O(d) | O(d) | O(d) |
| cartesianPower構築 | O(n) | 反復はproductと同じ | O(n) |
| subsets(mask) | O(bit幅) | O(set bit数) | O(set bit数) |

現在のproductはrepeat=0でO(n)、正repeatの空poolでO(d)の初期化を行います。
CartesianPowerは0/負repeatでも入力全体を保存します。不要初期化の改善案は性能基準未達のため未採用です。
列挙数は順列n!/(n-r)!、組合せC(n,r)、同一pool直積n^dです。
実装は列挙総数をintで計算しません。1件の長さやpool保存領域は利用可能メモリに収まる必要があります。
`std/algorithm.product(pools)`は全結果を返すeager APIです。lazy版とは引数も契約も異なります。
旧`algorithmutils.permutation` / `combination`は同じ実装への互換入口として維持します。
Nimのseq代入は内容コピーを伴う場合があり、productは内部のd個のpoolへ各n要素をコピーする上界を記載しています。

閉区間を使う順序型イテレータは終端を返して停止します。終端が型の最大値の場合も同じです。
