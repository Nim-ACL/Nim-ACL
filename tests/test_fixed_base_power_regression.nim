import std/math
import atcoder/extra/math/fixed_base_power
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

let ranges=[0'u64,1,255,256,32767,32768,32769,998244351,998244352,998244353,high(uint64)]
for bw in [1,5,8,12]:
  let powers=initFixedBasePowers(Mint.init(17),Mint.init(1),high(uint64),bw)
  for e in ranges: doAssert powers.pow(e)==binary(Mint.init(17),Mint.init(1),e)
let identity:Mat=[Mint.init(1),Mint.init(0),Mint.init(0),Mint.init(1)]
let matrix:Mat=[Mint.init(1),Mint.init(1),Mint.init(1),Mint.init(0)]
let matrixPowers=initFixedBasePowers(matrix,identity,257,5)
for e in 0'u64..257'u64: doAssert matrixPowers.pow(e)==binary(matrix,identity,e)
rejects matrixPowers.pow(258)
rejects initFixedBasePowers(matrix,identity,256,0)
rejects default(FixedBasePowers[Mat]).pow(0)
let emptyPower=initFixedBasePowers(matrix,identity,0)
doAssert emptyPower.pow(0)==identity
rejects emptyPower.pow(1)

echo "regression OK"
