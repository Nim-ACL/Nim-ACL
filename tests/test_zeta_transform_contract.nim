import atcoder/modint
import atcoder/extra/math/zeta_transform
import support/zeta_transform_domain

proc foldOracle[T](values: openArray[T]; subset, inverse: bool): seq[T] =
  ## Evaluate the definition directly by visiting all index pairs.
  mixin `+=`, `-=`
  result = newSeq[T](values.len)
  for target in 0 ..< values.len:
    for source in 0 ..< values.len:
      let included =
        if subset: (source and target) == source
        else: (source and target) == target
      if not included: continue
      var remaining = source xor target
      var odd = false
      while remaining != 0:
        odd = not odd
        remaining = remaining and (remaining - 1)
      if inverse and odd: result[target] -= values[source]
      else: result[target] += values[source]

proc checkAll[T](values: openArray[T]) =
  let saved = @values
  let subZeta = foldOracle(values, true, false)
  let superZeta = foldOracle(values, false, false)
  let subInverse = foldOracle(values, true, true)
  let superInverse = foldOracle(values, false, true)
  doAssert zeta_transform(values) == superZeta
  doAssert zeta_transform(values, subset=true) == subZeta
  doAssert movius_transform(values) == superInverse
  doAssert movius_transform(values, subset=true) == subInverse
  doAssert zeta_subset(values) == subZeta
  doAssert zeta_superset(values) == superZeta
  doAssert movius_subset(values) == subInverse
  doAssert movius_superset(values) == superInverse
  doAssert movius_subset(zeta_subset(values)) == saved
  doAssert movius_superset(zeta_superset(values)) == saved
  doAssert @values == saved

doAssert ATCODER_ZETA_TRANSFORM_HPP == 1

# ABC487 G: the previous default updater was rejected by Nim 2.2.10.
let singleton = [modint998244353.init(1)]
doAssert zeta_subset(singleton) == @singleton

var backing = @[999, 2, 5, -3, 7, 888]
checkAll(backing.toOpenArray(1, 4))
var detached = zeta_subset(backing.toOpenArray(1, 4))
detached[0] = 42
doAssert backing == @[999, 2, 5, -3, 7, 888]

let labels = [Label(value: 2), Label(value: 5), Label(value: -3), Label(value: 7)]
checkAll(labels)
var calls = 0
proc subtract(a: var Label; b: Label) =
  inc calls
  a.value -= b.value
doAssert movius_subset(labels, subt=subtract) == foldOracle(labels, true, true)
doAssert calls == 4
doAssert labels[0].value == 2 and labels[3].value == 7

type
  Static = StaticModInt[998244353]
  Dynamic = DynamicModInt[461]
  OtherDynamic = DynamicModInt[462]

checkAll([Static.init(2), Static.init(5), Static.init(-3), Static.init(7)])
OtherDynamic.setMod(17)
let other = OtherDynamic.init(16)
for modulus in [1, 12, 998244353]:
  Dynamic.setMod(modulus)
  checkAll([Dynamic.init(2), Dynamic.init(5), Dynamic.init(-3), Dynamic.init(7)])
  doAssert OtherDynamic.getMod() == 17
  doAssert other.val() == 16
echo "ZETA_PUBLIC_API_OK"
