# WaveletMatrix

`WaveletMatrix` は、静的な整数列に対して、区間内の順位統計や出現回数を高速に求める data structure です。

座標圧縮版の `CompressedWaveletMatrix` も提供されています。

## import

~~~nim
import atcoder/extra/structure/wavelet_matrix
~~~

## 型

~~~nim
type WaveletMatrix[T, MAXLOG]
type CompressedWaveletMatrix[T, MAXLOG]
~~~

`MAXLOG` は扱う値の bit 幅です。

## コンストラクタ

~~~nim
proc initWaveletMatrix[T](v: seq[T], MAXLOG: static[int]): WaveletMatrix[T, MAXLOG]
proc initCompressedWaveletMatrix[T](v: seq[T], MAXLOG: static[int]): CompressedWaveletMatrix[T, MAXLOG]
~~~

## 操作

~~~nim
proc access(wm, k): T
proc rank(wm, x, r): int

proc kth_smallest(wm, p: Slice[int], k): T
proc kth_largest(wm, p: Slice[int], k): T

proc range_freq(wm, p: Slice[int], upper): int
proc range_freq(wm, p: Slice[int], lower, upper): int

proc prev_value(wm, p: Slice[int], upper): T
proc next_value(wm, p: Slice[int], lower): T
~~~

主な意味は次の通りです。

- `access(k)`: `v[k]`
- `rank(x, r)`: `v[0 ..< r]` に含まれる `x` の個数
- `kth_smallest(l ..< r, k)`: `v[l ..< r]` の`k`番目に小さい値
- `kth_largest(l ..< r, k)`: `v[l ..< r]` の`k`番目に大きい値
- `range_freq(l ..< r, upper)`: `v[l ..< r]`に含まれる`upper`未満の個数
- `range_freq(l ..< r, lower, upper)`: `lower <= x < upper`を満たす個数

範囲引数は`Slice[int]`です。`l .. r`は両端を含み、半開区間には`l ..< r`を渡します。
`BackwardsIndex`を含む`RangeType`全体には対応していません。
順位を取得するqueryでは、区間が非空で`0 <= k < r - l`である必要があります。

符号付き整数型で `MAXLOG == sizeof(T) * 8` の場合は、型の全範囲を数値順に扱います。`matrix` の最上位レベルには符号ビットを反転して格納し、値取得・順序統計は元の値を返します。狭い幅の非圧縮版には指定幅に収まる非負の値を渡してください。狭い幅で負数を扱う場合は座標圧縮版を利用できます。範囲頻度は格納値域外の境界を扱い、非圧縮版の rank は `uint8` などにも対応します。これらの修正はタグ v0.5.3 には含まれません。

## 使用例

<!-- nim-line-numbers -->
~~~nim
let v = @[3, 1, 4, 1, 5, 9, 2, 6]
let wm = initWaveletMatrix[int](v, 4)

doAssert wm.access(0) == 3
doAssert wm.rank(1, 4) == 2
doAssert wm.kth_smallest(0 ..< 8, 0) == 1
doAssert wm.kth_largest(0 ..< 8, 0) == 9
doAssert wm.range_freq(0 ..< 8, 5) == 5
~~~

## CompressedWaveletMatrix

値が大きい場合や、整数以外の順序付き値を扱いたい場合は `CompressedWaveletMatrix` を使います。

~~~nim
let v = @[100, 10, 100, 50]
let wm = initCompressedWaveletMatrix[int](v, 2)

doAssert wm.access(0) == 100
doAssert wm.rank(100, 4) == 2
~~~

## 計算量

列長を `n`、bit 幅を `MAXLOG` とすると、

- 構築: `O(n MAXLOG)`
- 各 query: `O(MAXLOG)`

です。
