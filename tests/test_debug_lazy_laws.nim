import std/random
import atcoder/extra/debug/[lazy_laws, shrink_case]

type S = tuple[sum,size:int]
type F = tuple[a,b:int]
proc op(x,y:S):S = (x.sum+y.sum,x.size+y.size)
proc mapping(f:F,x:S):S = (f.a*x.sum+f.b*x.size,x.size)
proc composition(f,g:F):F = (f.a*g.a,f.a*g.b+f.b)
proc reversed(f,g:F):F = composition(g,f)
proc wrongMapping(f:F,x:S):S = (f.a*x.sum+f.b,x.size)
proc wrongOp(x,y:S):S = (x.sum-y.sum,x.size+y.size)
proc wrongComposition(f,g:F):F = (f.a,g.b)
const zero:S = (0,0)
const identity:F = (1,0)
var rng = initRand(20261226)
var values = @[zero,(sum:1,size:1)]
var actions = @[identity,(a:0,b:1),(a:0,b:0)]
for i in 0..<6:
  values.add (rng.rand(0..6),rng.rand(1..4))
  actions.add (rng.rand(0..2),rng.rand(0..3))
doAssert checkLazyAction(values,actions,op,zero,mapping,composition,identity).isNone
doAssert checkLazyAction(values,actions,op,zero,mapping,reversed,identity).get.law == "composition order"
doAssert checkLazyAction(values,actions,op,zero,wrongMapping,composition,identity).isSome
doAssert checkLazyAction(values,actions,wrongOp,zero,mapping,composition,identity).isSome
doAssert diagnoseLazyAction(values,actions,wrongOp,zero,mapping,composition,identity).get.law == "value monoid: associativity"
doAssert diagnoseLazyAction(values,actions,op,zero,mapping,wrongComposition,identity).get.law == "action monoid: left identity"
proc simplerValue(x:S):seq[S] =
  for sum in smallerInt(x.sum): result.add (sum,x.size)
  for size in smallerInt(x.size):
    if size > 0 or x.sum == 0: result.add (x.sum,size)
proc simplerAction(x:F):seq[F] =
  for a in smallerInt(x.a): result.add (a,x.b)
  for b in smallerInt(x.b): result.add (x.a,b)
let reduced = shrinkLazyActionFailure(values,actions,op,zero,mapping,reversed,identity,
  simplerValue=simplerValue,simplerAction=simplerAction)
doAssert reduced.isSome
let failure = reduced.get
doAssert failure.failure.law == "composition order"
doAssert failure.values.len == 1 and failure.actions.len == 2
echo failure
