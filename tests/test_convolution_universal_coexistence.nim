import atcoder/extra/math/convolution_universal as universal
import atcoder/convolution as standard
import atcoder/modint

type Mint = modint998244353
for n in [0, 1, 61]:
  var a = newSeq[Mint](n)
  var b = newSeq[Mint](n + 1)
  for i in 0 ..< a.len: a[i] = Mint.init(i - 3)
  for i in 0 ..< b.len: b[i] = Mint.init(i mod 5 - 1)
  var expected = newSeq[Mint](if n == 0: 0 else: 2 * n)
  for i, x in a:
    for j, y in b:
      expected[i + j] += x * y
  doAssert universal.convolution(a, b) == expected
  doAssert standard.convolution(a, b) == expected

type Coefficient = distinct int
converter asInt(x: Coefficient): int = int(x)

doAssert Mint.init(Coefficient(-3)) == Mint.init(-3)
doAssert universal.convolution(@[-3'i32, 2], @[4'i32, 5]) ==
  @[998244341'i32, 998244346, 10]
