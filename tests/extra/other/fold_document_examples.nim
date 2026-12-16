import std/math
import atcoder/modint
import atcoder/extra/math/[bigint, formal_power_series, ntt]
import atcoder/extra/numeric/[bigint_identities, modint_identities]
import atcoder/extra/other/fold_operators

type Mint = modint998244353
let polys: seq[FPS[Mint]] = @[
  @[Mint.init(1), Mint.init(1)],
  @[Mint.init(2), Mint.init(1)],
  @[Mint.init(3), Mint.init(1)]]
let f = polys.allProd()
doAssert f == @[Mint.init(6), Mint.init(11), Mint.init(6), Mint.init(1)]
doAssert allProd(newSeq[FPS[Mint]](), @[Mint.init(1)]) == @[Mint.init(1)]
let weights = [Mint.init(2), Mint.init(3), Mint.init(5)]
doAssert weights.allSum() == Mint.init(10)
doAssert weights.allProd() == Mint.init(30)
doAssert allProd([initBigInt(123), initBigInt(456)]) == initBigInt(56088)
type Matrix = array[2, array[2, int]]
proc `*`(a, b: Matrix): Matrix =
  for i in 0 ..< 2:
    for j in 0 ..< 2:
      for k in 0 ..< 2:
        result[i][j] += a[i][k] * b[k][j]
let a: Matrix = [[1, 1], [0, 1]]
let b: Matrix = [[1, 0], [1, 1]]
let identity: Matrix = [[1, 0], [0, 1]]
doAssert allProd([a,b]) == a*b and a*b != b*a
doAssert allProd(newSeq[Matrix](), identity) == identity

type Affine = tuple[scale, offset: int]
proc compose(a,b: Affine): Affine = (a.scale*b.scale, a.scale*b.offset+a.offset)
let functions: seq[Affine] = @[(2,1), (3,4), (5,6)]
doAssert functions.foldAssociative(compose) == (30,45)
doAssert ["A", "B", "C"].foldAssociative(`&`) == "ABC"

let terms = [1e16, 1.0, -1e16, 1.0]
doAssert sum(terms) == 1.0
doAssert terms.allSum() == 0.0
doAssert prod([2,3,5]) == 30
echo "document examples passed"
