# Slide Min / Slide Max

`slideMin` は、長さ `k` の sliding window minimum を求めます。  
`slideMax` は sliding window maximum を求めます。

## import

~~~nim
import atcoder/extra/dp/slide_min
~~~

## 使用例

<!-- nim-line-numbers -->
~~~nim
import atcoder/extra/dp/slide_min

let a = @[4, 2, 5, 1, 3]

let mn = slideMin(a, 3)
let mx = slideMax(a, 3)

doAssert mn[^3 .. ^1] == @[2, 1, 1]
doAssert mx[^3 .. ^1] == @[5, 5, 5]
~~~

## 戻り値について

窓長 `k` は正とします。既定では完全な窓のみを返し、`k > a.len` なら空列です。`cut_first = false` では長さ `a.len` の列を返し、各位置を右端とする最大 `k` 要素の窓を扱います。両関数とも順序比較が可能な要素型を使用できます。

## 計算量

列の長さを `n` とすると、

- `O(n)`

です。
