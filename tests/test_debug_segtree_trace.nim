import atcoder/segtree
import atcoder/extra/debug/seg_trace
type Value=object
  x:int
var calls:seq[string]
var copies=0
proc `=copy`(dst:var Value,src:Value) =
  inc copies
  dst.x=src.x
proc op(a,b:Value):Value =
  calls.add "op:" & $a.x & ":" & $b.x
  Value(x:a.x+b.x)
proc identity():Value =
  calls.add "identity"
  Value(x:0)
proc `$`(a:Value):string =
  doAssert false,"custom formatter must not run"
  $a.x
proc pred(a:Value):bool =
  calls.add "pred:" & $a.x
  a.x<=6
proc index():int =
  calls.add "index"
  1
proc assigned():Value =
  calls.add "assigned"
  Value(x:3)
proc run[ST:SegTree](tree:var ST):seq[int] =
  tree[index()]=assigned()
  result.add tree.get(index()).x
  result.add tree.prod(0..<4).x
  result.add tree.all_prod().x
  result.add tree.max_right(0,pred)
  result.add tree.min_left(4,pred)

var a=initSegTree[Value](@[Value(x:1),Value(x:2),Value(x:3),Value(x:4)],op,identity)
var b=initSegTree[Value](@[Value(x:1),Value(x:2),Value(x:3),Value(x:4)],op,identity)
var other=initSegTree[Value](@[Value(x:0)],op,identity)
calls.setLen(0)
copies=0
let expected=run(a)
let prior=calls
let priorCopies=copies
calls.setLen(0)
copies=0
let alias=addr b
when defined(naclTraceDS) or defined(naclTraceAll):
  var log=initExecutionTrace(4000)
  var inner=initExecutionTrace(40)
traceSeg(log,b):
  let actual=run(alias[])
  doAssert actual==expected and calls==prior and copies==priorCopies
  discard other.all_prod()
  # Inner scope must restore the previous scope even on exception.
  try:
    traceSeg(inner,other):
      discard other.prod(0..<1)
      raise newException(ValueError,"intentional")
  except ValueError: discard
  discard b.all_prod()
when defined(naclTraceDS) or defined(naclTraceAll):
  var resultCount=0
  for e in log.events:
    if e.kind=="ds/result":inc resultCount
  doAssert resultCount==6
  doAssert inner.events.len>0
echo "evaluation/alias/custom formatting/scope PASS"
