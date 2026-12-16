# Order-preserving balanced folds

Import `atcoder/extra/other/fold_operators` for balanced folds over arrays and sequences. Use the [original fold](fold.html) import for its typed procedure value. When both modules are in scope, use the qualified names `fold_operators.foldAssociative` and `fold.fold_associative`.

`foldAssociative(items, op)` reduces a sequence or fixed-size array as an `openArray[T]` and returns `T`. Pass an associative operator or `proc(a, b: T): T`. The existing two-argument form returns `default(T)` for an empty input. `foldAssociative(items, op, identity)` returns the supplied identity for empty input. A singleton is returned without invoking the operation. Nim treats `fold_associative` as the same identifier.

`allProd(items)` and `allSum(items)` perform balanced multiplication and addition. An empty input uses the visible `one(T)` or `zero(T)`. It raises `ValueError` when no provider is available. Use `allProd(items, identity)` or `allSum(items, identity)` to supply an identity explicitly, for example when matrix dimensions determine the identity. Nonempty inputs need no identity. A segment tree's `tree.allProd()` returns the stored aggregate of its registered operation in O(1).

## Sequential and balanced aggregation

In all three supported Nim versions, `std/math.sum` starts with `default(T)` and `prod` starts with `T(1)`. Both process elements from left to right. A balanced fold combines adjacent ranges. In the product example, `I` is the multiplicative identity.

~~~text
std/math.prod    I ─× A ─× B ─× C ─× D ─× E
allProd             A   B   C   D   E
                     └─×─┘   └─×─┘   │
                       AB      CD     │
                         └──×──┘      │
                            ABCD ──×──┘
~~~

Sequentially multiplying N linear polynomials costs O(N²) coefficient operations: multiplying the accumulated product by the k-th linear factor takes O(k). In a balanced tree with a sufficiently large NTT backend, each round costs O(N log(factors per group)), for O(N log² N) total. Coefficient types without an NTT path and uneven factor degrees depend on the provider and intermediate degrees. The working copy occupies O(N) elements, in addition to coefficient storage and convolution workspace.

Floating-point rounding makes addition non-associative, so a pairwise sum can differ from the sequential sum. Regrouping fixed-width integer operations can also change whether an intermediate overflows. Keep intermediate values within the operation’s domain. A type may not determine runtime matrix dimensions or the required FPS truncation length. Supply the appropriate identity matrix or constant unit series for an empty fold. An operation that mutates a shared referent can change caller-owned state.

## Examples

For ABC381 G, collect the linear factors in a `seq[FormalPowerSeries[Q]]`, then write `let f = polys.allProd()`. These examples exercise several coefficient types and operations.

~~~nim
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
~~~
