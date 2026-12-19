import atcoder/modint
import atcoder/extra/math/batch_inverse
proc oldInverse(x,p:int): int =
  var (a,b,u,v)=(x,p,1,0)
  while b>0:
    let q=a div b
    (a,b)=(b,a-q*b)
    (u,v)=(v,u-q*v)
  (u mod p + p) mod p
proc inverses[T](kind:typedesc[T], count:int) =
  let p=T.mod
  var state=7007'u64
  var elements:seq[T]
  for i in 0..<count:
    state=(state*48271) mod 2147483647'u64
    let raw = if i<5: (i+p-2) mod p elif p<300: i mod p else: int(state mod uint64(p))
    let x=T.init(raw)
    let iref=T.init(oldInverse(raw,p))
    doAssert x.inv()==iref
    doAssert T.init(37)/x==T.init(37)*iref
    if raw!=0 and x*iref==T.init(1) and elements.len<256: elements.add(x)
  let batched=elements.batchInv()
  for i,x in elements: doAssert x*batched[i]==T.init(1)
type Dyn = DynamicModInt[-1]
for m in [1,2,4,15,17,101]:
  Dyn.setMod(m)
  inverses(Dyn,m+5)
inverses(StaticModInt[1],8)
inverses(StaticModInt[2],8)
inverses(StaticModInt[4],9)
inverses(StaticModInt[15],20)
inverses(StaticModInt[17],22)
inverses(StaticModInt[101],106)
inverses(modint998244353,32768)
inverses(modint1000000007,32768)
echo "static prime and fallback inverse regressions PASS"
