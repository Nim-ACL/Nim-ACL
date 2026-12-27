import atcoder/[lazysegtree,dsu,fenwicktree]
import atcoder/extra/debug/[lazy_trace,dsu_trace,fenwick_trace]

type S = tuple[sum,n:int]
type F = distinct int
var arithmeticCalls,formatCalls,indexCalls:int
proc op(a,b:S):S =
  inc arithmeticCalls
  (a.sum+b.sum,a.n+b.n)
proc e():S = (0,0)
proc mapping(f:F,a:S):S =
  inc arithmeticCalls
  (a.sum+int(f)*a.n,a.n)
proc composition(f,g:F):F =
  inc arithmeticCalls
  F(int(f)+int(g))
proc id():F=F(0)
proc `$`(f:F):string =
  inc formatCalls
  $int(f)
proc idx(i:int):int =
  inc indexCalls
  i
proc helper[ST:LazySegTree](st:var ST):int =
  st.apply(idx(0)..<idx(3),F(2))
  st.prod(idx(0)..<idx(3)).sum

proc lazyCase(traced:bool):tuple[answer,calls,formats,indices:int] =
  var tree=initLazySegTree[S,F](@[(1,1),(2,1),(3,1)],op,e,mapping,composition,id)
  var other=initLazySegTree[S,F](@[(0,1)],op,e,mapping,composition,id)
  arithmeticCalls=0;formatCalls=0;indexCalls=0
  var answer=0
  template actions() =
    for i in 0..<4:
      if i==1: continue
      if i==3: break
      answer+=helper(tree)
    lazysegtree.set(tree,1,(7,1))
    answer+=tree.get(1).sum
    # An unrelated tree must not be attributed to the selected tree.
    other.apply(0,F(1))
  if traced:
    traceLazyFile(tree,"lazy-review.json"):
      actions()
  else:
    actions()
  (answer,arithmeticCalls,formatCalls,indexCalls)
let baseline=lazyCase(false)
doAssert lazyCase(true)==baseline
doAssert baseline.formats==0 and baseline.indices==8

proc early():int =
  var b=initFenwickTree[int](2)
  traceFenwickFile(b,"early.json"):
    b.add(0,4)
    return b.sum(0..<2)
doAssert early()==4

proc addGeneric[T](b:var T, p,x:int) = b.add(p,x)
var bit=initFenwickTree[int](4)
var otherBit=initFenwickTree[int](4)
traceFenwickFile(bit,"fenwick-review.json"):
  addGeneric(bit,0,3)
  otherBit.add(0,100)
  traceFenwickFile(otherBit,"fenwick-inner.json"):
    otherBit.add(1,7)
    doAssert otherBit.sum(0..<4)==107
  bit.add(3,-1)
  doAssert bit.sum(0..<4)==2
let uf=initDSU(4)
let alias=uf
let otherUf=initDSU(4)
traceDsuFile(uf,"dsu-review.json"):
  alias.merge(0,1)
  alias.merge(2,3)
  alias.merge(0,2)
  otherUf.merge(0,3)
  doAssert alias.same(0,1)
  doAssert alias.size(0)==4
  discard alias.leader(3)
# Bounded metadata must leave room for actual operations even for large trees.
var bigBit=initFenwickTree[int](5000)
traceFenwickFile(bigBit,"fenwick-large.json"):
  bigBit.add(4999,2)
  doAssert bigBit.sum(4999..<5000)==2
let bigUf=initDSU(5000)
traceDsuFile(bigUf,"dsu-large.json"):
  bigUf.merge(0,4999)
  doAssert bigUf.same(0,4999)
when defined(naclTraceDS):
  import std/[json,sequtils]
  proc operations(path,kind:string):seq[string] =
    for e in parseFile(path)["events"]:
      if e["kind"].getStr==kind: result.add e["after"].getStr
  doAssert operations("lazy-review.json","ds/operation")== @["apply","prod","apply","prod","set","get"]
  doAssert operations("fenwick-review.json","fenwick/operation")== @["add","add","sum"]
  doAssert operations("fenwick-inner.json","fenwick/operation")== @["add","sum"]
  doAssert operations("early.json","fenwick/operation")== @["add","sum"]
  doAssert operations("dsu-review.json","dsu/operation")== @["merge","merge","merge","same","size","leader"]
  doAssert operations("fenwick-large.json","fenwick/operation")== @["add","sum"]
  doAssert operations("dsu-large.json","dsu/operation")== @["merge","same"]
  doAssert parseFile("fenwick-large.json")["omitted"].getInt>0
  let largeDsu=parseFile("dsu-large.json")
  doAssert largeDsu["omitted"].getInt>0 and largeDsu["omittedCheckpoints"].getInt>0
  doAssert largeDsu["events"].len<4000
  let d= parseFile("dsu-review.json")
  doAssert d["checkpoints"].len==24
echo "file API meaning, scopes, aliases and operation counts PASS"
