when defined(reverseImports):
  import atcoder/[segtree, lazysegtree]
  import atcoder/extra/other/fold_operators
else:
  import atcoder/extra/other/fold_operators
  import atcoder/[segtree, lazysegtree]
import std/[deques, math]
import atcoder/modint
import atcoder/extra/math/[bigint, internal_rationals, quadratic_field, formal_power_series, ntt_quadratic_field]
import atcoder/extra/numeric/[bigint_identities, rational_identities, modint_identities, quadratic_identities]

proc maxPair(a, b: int): int = max(a,b)
proc negInf(): int = low(int)
proc mapIdentity(f, s: int): int = s
proc combineIdentity(a,b: int): int = 0
proc identity(): int = 0
var tree = initSegTree[int](@[2, 3, 5], maxPair, negInf)
var lazyTree = initLazySegTree[int,int](@[2, 3, 5], maxPair, negInf,
  mapIdentity, combineIdentity, identity)
doAssert tree.allProd() == 5 and allProd(tree) == 5
doAssert lazyTree.allProd() == 5 and allProd(lazyTree) == 5
doAssert [2,3,5].allProd() == 30
doAssert [2,3,5].allSum() == 10 and sum([2,3,5]) == 10

type
  Mint = modint998244353
  Big = typeof(initBigInt(0))
  Rat = Rational[int]
  Q = Mint{5}
doAssert allProd([Mint.init(2),Mint.init(3)]) == Mint.init(6)
doAssert allSum(newSeq[Mint]()).val == 0
doAssert allProd([initBigInt(123),initBigInt(456)]) == initBigInt(56088)
doAssert allProd(newSeq[Big]()) == initBigInt(1)
doAssert allSum([initRational(1,2),initRational(1,3)]) == initRational(5,6)
doAssert allProd(newSeq[Rat]()) == initRational(1,1)
doAssert allProd([Q.init(1,1),Q.init(1,-1)]) == Q.init(-4)
doAssert allProd(newSeq[Q]()) == Q.init(1)

# ABC381-style factors, with a constant and a quadratic mixed into the
# product to exercise uneven degrees, an odd number of factors and a deque.
var polys: seq[FormalPowerSeries[Q]]
let p = Q.init(2,1)
let c1 = Q.init(3)
let c2 = Q.init(5)
var power = Q.init(1)
for i in 0..<5:
  polys.add(@[c2, c1 * power])
  power *= p
polys.add(@[Q.init(4)])
polys.add(@[Q.init(7),Q.init(2),Q.init(3)])
let f = polys.allProd()
var queue = polys.toDeque
while queue.len > 1:
  let x = queue.popFirst()
  let y = queue.popFirst()
  queue.addLast(ntt_quadratic_field.multiply_naive(x, y))
doAssert f == queue[0]
let x = Q.init(2,3)
var oracle = Q.init(1)
for poly in polys:
  var value = Q.init(0)
  for j in countdown(poly.high,0):
    value = value * x + poly[j]
  oracle *= value
var found = Q.init(0)
for j in countdown(f.high,0):
  found = found * x + f[j]
doAssert found == oracle
echo "providers and tree overloads passed"
