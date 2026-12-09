import atcoder/convolution
import atcoder/extra/math/convolution_int128
import atcoder/extra/numeric/int128

proc exactConvolution[T: SomeInteger](a, b: seq[T]): seq[Int128] =
  if a.len == 0 or b.len == 0:
    return @[]
  result = newSeq[Int128](a.len + b.len - 1)
  for i, x in a:
    for j, y in b:
      result[i + j] += Int128(x) * Int128(y)

let signed = @[2, 3]
let factor = @[4, 5]
doAssert convolution_int128(signed, factor) == @[Int128(8), Int128(22), Int128(15)]
doAssert convolution_ll(signed, factor) == @[8, 22, 15]
for (a, b) in [
    (newSeq[int](), @[1]),
    (@[0, 0], @[-5, 7, 0]),
    (@[low(int), high(int)], @[-1, 1])]:
  doAssert convolution_int128(a, b) == exactConvolution(a, b)

let wide = @[high(uint64), 1'u64, 0'u64]
let small = @[1'u64, 2'u64]
doAssert convolution_int128(wide, small) == exactConvolution(wide, small)

# Both inputs exceed the small-size cutoff and still fit the centered CRT interval.
var a = newSeq[int](61)
var b = newSeq[int](65)
for i in 0 ..< a.len:
  a[i] = (i mod 17 - 8) shl 32
for i in 0 ..< b.len:
  b[i] = (i mod 13 - 6) shl 40
doAssert convolution_int128(a, b) == exactConvolution(a, b)
