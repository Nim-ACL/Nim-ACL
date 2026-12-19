import std/math
import atcoder/extra/math/fixed_base_power_998244353
import atcoder/modint
import atcoder/extra/math/quadratic_field
type
  Mint = modint998244353
  R15 = StaticModInt[15]
  R1 = StaticModInt[1]
  Dynamic = DynamicModInt[70]
  E = QF[Mint,5]
  Split = QF[Mint,1]
  E15 = QF[R15,1]
  Mat = array[4,Mint]

template rejects(call: untyped) =
  block:
    var rejected = false
    try: discard call
    except ValueError: rejected = true
    doAssert rejected

proc `*`(a,b:Mat):Mat =
  [a[0]*b[0]+a[1]*b[2], a[0]*b[1]+a[1]*b[3],
   a[2]*b[0]+a[3]*b[2], a[2]*b[1]+a[3]*b[3]]

proc binary[T](base,identity:T; exponent:uint64):T =
  mixin `*`
  var
    x=base
    e=exponent
  result=identity
  while e>0:
    if (e and 1) != 0: result=result*x
    e=e shr 1
    if e>0: x=x*x

let specialized=initFixedBase998(Mint.init(17))
let allZero=initFixedBase998(Mint.init(0))
doAssert allZero.pow(0)==Mint.init(1)
doAssert allZero.pow(998244352)==Mint.init(0)
rejects default(FixedBase998).pow(1)
let ranges=[0'u64,1,255,256,32767,32768,32769,998244351,998244352,998244353,high(uint64)]
for e in ranges:
  doAssert specialized.pow(e)==binary(Mint.init(17),Mint.init(1),e)

echo "regression OK"

proc retainedCopy(): FixedBase998 =
  var original = initFixedBase998(Mint.init(17))
  result = original
  original = initFixedBase998(Mint.init(9))
  doAssert original.pow(5) == Mint.init(9) ^ 5

let retained = retainedCopy()
let another = initFixedBase998(Mint.init(-1))
let ones = initFixedBase998(Mint.init(1))
var seed = 17'u64
for i in 0 ..< 128:
  seed = (seed xor (seed shl 13))
  seed = (seed xor (seed shr 7))
  seed = (seed xor (seed shl 17))
  doAssert retained.pow(seed) == binary(Mint.init(17), Mint.init(1), seed)
  doAssert another.pow(seed) == Mint.init(if (seed and 1) == 0: 1 else: -1)
  doAssert ones.pow(seed) == Mint.init(1)
