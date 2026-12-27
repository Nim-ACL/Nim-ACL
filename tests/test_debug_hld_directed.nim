import std/[random,algorithm]
import atcoder/extra/graph/graph_template
import atcoder/extra/tree/heavy_light_decomposition
import atcoder/extra/debug/tree_trace
type Aff=tuple[a,b:int]
type Mat=array[4,int]
const p=101
proc combine(a,b:Aff):Aff=(a.a*b.a mod p,(a.b*b.a+b.b) mod p)
proc multiply(a,b:Mat):Mat =
  for i in 0..1:
    for j in 0..1:
      for k in 0..1: result[2*i+j]=(result[2*i+j]+a[2*i+k]*b[2*k+j]) mod p
proc concatenate(a,b:string):string=a&b
proc path(parent:seq[int],u,v:int,edge:bool):seq[int] =
  var a,b:seq[int]
  var x=u
  while x>=0: a.add x; x=parent[x]
  x=v
  while x>=0: b.add x; x=parent[x]
  while a.len>0 and b.len>0 and a[^1]==b[^1]:
    x=a.pop(); discard b.pop()
  result=a
  if not edge: result.add x
  b.reverse(); result.add b
var rng=initRand(38)
for t in 0..<300:
  let n=rng.rand(1..30)
  var g=initGraph(n)
  var parent=newSeq[int](n)
  parent[0]= -1
  for v in 1..<n:
    parent[v]=rng.rand(0..<v)
    g.addBiEdge(v,parent[v],1)
  let h=initHeavyLightDecomposition(g)
  var strings=newSeq[string](n)
  var aff=newSeq[Aff](n)
  var mat=newSeq[Mat](n)
  for i in 0..<n:
    strings[i]="[" & $i & "]"
    aff[i]=(rng.rand(0..<p),rng.rand(0..<p))
    for j in 0..3: mat[i][j]=rng.rand(0..<p)
  proc foldString(l,r:int,rev:bool):string =
    for i in l..<r:
      result.add strings[h.rev[if rev:r-1-(i-l) else:i]]
  proc foldAff(l,r:int,rev:bool):Aff =
    result=(1,0)
    for i in l..<r:
      result=combine(result,aff[h.rev[if rev:r-1-(i-l) else:i]])
  proc foldMat(l,r:int,rev:bool):Mat =
    result=[1,0,0,1]
    for i in l..<r:
      result=multiply(result,mat[h.rev[if rev:r-1-(i-l) else:i]])
  when defined(naclTraceGraph) or defined(naclTraceAll):
    var log=initExecutionTrace(400)
  traceTree(log,h):
    for q in 0..<20:
      let (u,v)=(rng.rand(0..<n),rng.rand(0..<n))
      for (a,b) in [(u,v),(v,u)]:
        for edge in [false,true]:
          let vertices=path(parent,a,b,edge)
          var expected=""
          var ea:Aff=(1,0)
          var em:Mat=[1,0,0,1]
          for x in vertices:
            expected.add strings[x]
            ea=combine(ea,aff[x])
            em=multiply(em,mat[x])
          doAssert h.queryDirected(a,b,"",foldString,concatenate,edge)==expected
          doAssert h.queryDirected(a,b,(1,0),foldAff,combine,edge)==ea
          doAssert h.queryDirected(a,b,[1,0,0,1],foldMat,multiply,edge)==em
echo "24000 directional cases x 3 monoids PASS"
