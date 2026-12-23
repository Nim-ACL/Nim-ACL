import atcoder/extra/monoid/algebra_check

proc add3(a,b:int):int = (a+b) mod 3
proc mul3(a,b:int):int = a*b mod 3
proc neg3(a:int):int = (3-a) mod 3
proc badSubtract(a,b:int):int = (3+a-b) mod 3
proc badMapping(f,x:int):int = add3(f,x)

type Affine = tuple[scale,offset:int]
type Summary = tuple[total,count:int]
proc appendSummary(a,b:Summary):Summary = (add3(a.total,b.total),add3(a.count,b.count))
proc mapAffine(f:Affine,x:Summary):Summary =
  (add3(mul3(f.scale,x.total),mul3(f.offset,x.count)), x.count)
proc composeAffine(f,g:Affine):Affine =
  (mul3(f.scale,g.scale),add3(mul3(f.scale,g.offset), f.offset))
proc composeBackwards(f,g:Affine):Affine = composeAffine(g,f)

let samples = [0,1,2]
doAssert checkMonoid(samples,add3,0).isNone
doAssert checkGroup(samples,add3,0,neg3,true).isNone
doAssert checkSemiring(samples,add3,mul3,0,1).isNone
let bad = checkMonoid(samples,badSubtract,0)
doAssert bad.isSome and bad.get.law == "associativity" and bad.get.operands == @["0","0","1"]
doAssert checkLazyAction(samples,samples,add3,0,badMapping,add3,0).get.law == "preserves unit"
var entries: seq[Summary]
var actions: seq[Affine]
for a in samples:
  for b in samples:
    entries.add((a,b))
    actions.add((a,b))
doAssert checkLazyAction(entries,actions,appendSummary,(0,0),mapAffine,composeAffine,(1,0)).isNone
doAssert checkLazyAction(entries,actions,appendSummary,(0,0),mapAffine,composeBackwards,(1,0)).get.law == "composition order"
