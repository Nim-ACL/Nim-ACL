import std/[random, options, os]
import atcoder/segtree
import atcoder/extra/debug/[seg_trace, stateful_test]

type
  Kind = enum Assign, Product
  Op = tuple[kind: Kind, l, r, value: int]
const n = 4

proc sum(a,b:int):int = a+b
proc wrongSum(a,b:int):int = a+b+ord(a>0 and b>0)
proc zero():int = 0

proc generate(rng:var Rand):seq[Op] =
  for i in 0..<20:
    if rng.rand(0..1)==0:
      result.add (Assign,rng.rand(0..<n),0,rng.rand(1..9))
    else:
      let l=rng.rand(0..n)
      result.add (Product,l,rng.rand(l..n),0)

proc valid(ops:seq[Op]):bool =
  for o in ops:
    if o.kind==Assign:
      if o.l notin 0..<n or o.value<0:return false
    elif o.l<0 or o.l>o.r or o.r>n:return false
  true

proc simpler(o:Op):seq[Op] =
  if o.kind==Assign:
    for x in smallerInt(o.value):result.add (o.kind,o.l,o.r,x)
  else:
    if o.l<o.r:result.add (o.kind,o.l+1,o.r,o.value)
    if o.l<o.r:result.add (o.kind,o.l,o.r-1,o.value)

proc reference(ops:seq[Op]):seq[int] =
  var a:array[n,int]
  for o in ops:
    case o.kind
    of Assign:
      a[o.l]=o.value
      result.add 0
    of Product:
      var value=0
      for i in o.l..<o.r:value+=a[i]
      result.add value

proc runTree[ST:SegTree](tree:var ST,ops:seq[Op]):seq[int] =
  for o in ops:
    case o.kind
    of Assign:
      tree.set(o.l,o.value)
      result.add 0
    of Product:
      result.add tree.prod(o.l..<o.r)

proc correct(ops:seq[Op]):seq[int] =
  var tree=initSegTree[int](n,sum,zero)
  runTree(tree,ops)

proc buggy(ops:seq[Op]):seq[int] =
  var tree=initSegTree[int](n,wrongSum,zero)
  runTree(tree,ops)

let normal=stressOperations(generate,correct,reference,valid,simpler,trials=500,seed=42)
doAssert normal.isNone
let found=stressOperations(generate,buggy,reference,valid,simpler,trials=500,seed=42)
doAssert found.isSome
let failure=found.get
echo "stateful correct 500 PASS, shrink ",failure.original.input.len," -> ",failure.minimized.value.len,
  " attempts ",failure.minimized.attempts," first ",failure.first.step,": ",failure.expected[failure.first.step]," / ",failure.actual[failure.first.step]
doAssert failure.minimized.value.len==3
when defined(naclTraceDS) or defined(naclTraceAll):
  proc replay[ST:SegTree](tree:var ST,ops:seq[Op],log:var ExecutionTrace):seq[int] =
    traceSeg(log,tree):
      for step,o in ops:
        var value=0
        case o.kind
        of Assign:tree.set(o.l,o.value)
        of Product:value=tree.prod(o.l..<o.r)
        result.add value
        checkpointOperationValue(log,step,"result",$value)
  proc replayBuggy(ops:seq[Op],log:var ExecutionTrace):seq[int] =
    var tree=initSegTree[int](n,wrongSum,zero)
    replay(tree,ops,log)
  proc replayCorrect(ops:seq[Op],log:var ExecutionTrace):seq[int] =
    var tree=initSegTree[int](n,sum,zero)
    replay(tree,ops,log)
  let fastPath=getTempDir()/("nacl-state-fast-" & $getCurrentProcessId() & ".json")
  let referencePath=getTempDir()/("nacl-state-ref-" & $getCurrentProcessId() & ".json")
  saveOperationReplay(failure,replayBuggy,replayCorrect,fastPath,referencePath)
  doAssert fileExists(fastPath) and fileExists(referencePath)
  removeFile(fastPath)
  removeFile(referencePath)
  var tiny=initExecutionTrace(0)
  checkpointOperationValue(tiny,0,"value","observed")
  doAssert tiny.omittedCheckpoints==1 and tiny.events.len==0
  try:
    saveOperationReplay(failure,replayCorrect,replayCorrect,fastPath,referencePath)
    doAssert false
  except ValueError: discard
  doAssert not fileExists(fastPath) and not fileExists(referencePath)
doAssert firstOperationDifference(@[1,2],@[1,3]).step==1
doAssert firstOperationDifference(@[1],@[1,2]).reason=="length"
doAssert firstOperationDifference(@[1],@[1]).step == -1
proc invalid(rng:var Rand):seq[Op] = @[(Assign,n,0,1)]
try:
  discard stressOperations(invalid,correct,reference,valid,trials=1)
  doAssert false
except ValueError: discard
proc wrongLength(input:seq[Op]):seq[int] = @[]
try:
  discard stressOperations(generate,wrongLength,reference,valid,trials=1)
  doAssert false
except ValueError: discard
proc tolerance(a,b:int):string =
  if abs(a-b)>1: "tolerance" else: ""
doAssert firstOperationDifference(@[1,2],@[2,3],tolerance).step == -1
doAssert firstOperationDifference(@[1],@[3],tolerance).reason == "tolerance"
