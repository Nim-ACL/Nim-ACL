# 要素順を保つ平衡集約

`atcoder/extra/other/fold_operators` は配列・列の平衡集約を提供します。[従来のfold](fold.html)の型付きproc値を保持するため、演算子版は独立したimportです。両方を同じスコープで使う場合は `fold_operators.foldAssociative` と `fold.fold_associative` を使い分けてください。

`foldAssociative(items, op)` は、`openArray[T]`（`seq[T]` または固定長配列）を入力順のまま結合的な演算で集約し、`T` を返します。演算子または `proc(a, b: T): T` を指定します。既存2引数版に合わせ、空入力は `default(T)` を返します。`foldAssociative(items, op, identity)` では空入力に明示した単位元を返します。単点では演算を呼びません。`fold_associative` は同じ識別子です。

`allProd(items)` は乗算、`allSum(items)` は加算による平衡集約です。空入力では対応する `one(T)` または `zero(T)` を使用し、providerがなければ `ValueError` になります。`allProd(items, identity)`・`allSum(items, identity)` で、行列の次元などに応じて単位元を明示できます。非空入力で単位元は不要です。Segment Treeの `tree.allProd()` は登録演算の全区間結果をO(1)で取得します。

## 逐次集約と平衡集約

対象Nim 3版の `std/math.sum` は `default(T)`、`prod` は `T(1)` から始め、左から1要素ずつ処理します。平衡集約は隣接区間同士を結合します。次の図の `I` は乗算の単位元です。

~~~text
std/math.prod    I ─× A ─× B ─× C ─× D ─× E
allProd             A   B   C   D   E
                     └─×─┘   └─×─┘   │
                       AB      CD     │
                         └──×──┘      │
                            ABCD ──×──┘
~~~

一次多項式N個を、現在の積に次の一次因子を順に掛けると、k個目はO(k)なので係数演算は合計O(N²)です。平衡集約で各段の積を十分な容量のNTTで処理する場合、段ごとにO(N log(段の因子数))、合計O(N log² N)です。NTTを利用できない係数型や、次数が偏る場合の実コストは畳み込み方式と中間次数に依存します。入力の作業用コピーはO(N)要素で、係数や要素内部が使用する領域および畳み込みの作業領域は別です。

浮動小数点は丸めのため厳密には結合的でなく、ペアワイズ加算の結果は逐次加算と異なる場合があります。固定幅整数では再結合によって途中でオーバーフローするかどうかが変わります。途中の値を含めて演算の定義域を満たしてください。動的な行列サイズや打切り精度は型から決まらないことがあるため、空集約では目的に合う単位行列・定数FPS等を明示してください。列の要素が参照を持つ場合、演算が参照先を変更すると呼出し元にも影響します。

## 使用例

ABC381 Gでは、一次因子を `seq[FormalPowerSeries[Q]]` に追加した後、`let f = polys.allProd()` と書けます。以下は係数型と演算の例です。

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
