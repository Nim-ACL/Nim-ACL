import std/math
import atcoder/extra/math/batch_inverse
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

doAssert batchInv(newSeq[Mint]()).len == 0
doAssert batchInv(newSeq[R1]()).len == 0
rejects batchInv(@[R1.init(0)])
var v = @[Mint.init(7),Mint.init(5),Mint.init(9),Mint.init(5)]
let before=v
let expected=batchInv(v)
doAssert v==before and expected.len==v.len
for i,item in expected: doAssert item==v[i].inv()
doAssert batchInv([v[0]]) == @[v[0].inv()]
rejects batchInv([v[0], Mint.init(0)])
for a in 0..<15:
  for b in 0..<15:
    let inPair=[R15.init(a),R15.init(b)]
    if gcd(a,15)==1 and gcd(b,15)==1:
      let outPair=batchInv(inPair)
      for i in 0..1: doAssert outPair[i]*inPair[i]==R15.init(1)
    else:
      rejects batchInv(inPair)
Dynamic.setMod(15)
let dynArray=[Dynamic.init(2),Dynamic.init(7)]
let dynResult=batchInv(dynArray)
for i in 0..1: doAssert dynResult[i]*dynArray[i]==Dynamic.init(1)
rejects batchInv([Dynamic.init(2),Dynamic.init(6)])
Dynamic.setMod(998244353)
doAssert batchInv([Dynamic.init(3)])[0]*Dynamic.init(3)==Dynamic.init(1)
let qfs=[E.init(2,1), E.init(1,3)]
let qInv=batchInv(qfs)
for i in 0..1:
  let product=qfs[i]*qInv[i]
  doAssert product.a==Mint.init(1) and product.b==Mint.init(0)
doAssert qfs[0].a==Mint.init(2) and qfs[0].b==Mint.init(1)
doAssert batchInv(newSeq[E]()).len==0
let qSingle=batchInv([E.init(2,1)])[0] * E.init(2,1)
doAssert qSingle.a==Mint.init(1) and qSingle.b==Mint.init(0)
rejects batchInv([Split.init(1,1)])
rejects batchInv([E15.init(3,0),E15.init(4,0)])
let qComposite=batchInv([E15.init(2,0)])[0]*E15.init(2,0)
doAssert qComposite.a==R15.init(1) and qComposite.b==R15.init(0)


echo "regression OK"
