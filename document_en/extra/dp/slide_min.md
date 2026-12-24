# Slide Min / Slide Max

`slideMin` computes sliding window minimum values.  
`slideMax` computes sliding window maximum values.

## Import

~~~nim
import atcoder/extra/dp/slide_min
~~~

## Example

<!-- nim-line-numbers -->
~~~nim
import atcoder/extra/dp/slide_min

let a = @[4, 2, 5, 1, 3]

let mn = slideMin(a, 3)
let mx = slideMax(a, 3)

doAssert mn[^3 .. ^1] == @[2, 1, 1]
doAssert mx[^3 .. ^1] == @[5, 5, 5]
~~~

## Return value note

The window length must be positive. By default, only complete windows are returned (empty if `k > a.len`). With `cut_first = false`, the output has length `a.len` and each position ends a window of up to `k` elements. Both functions require an ordered element type.

## Complexity

For a sequence of length `n`:

- `O(n)`
