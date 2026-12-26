import atcoder/lazysegtree
import atcoder/extra/debug/[lazy_trace, execution_trace]

type S = tuple[sum, size: int]
type F = tuple[a, b: int]
var calls: seq[string]
proc op(x,y:S):S = (calls.add "op"; (x.sum+y.sum,x.size+y.size))
proc e():S = (0,0)
proc mapping(f:F,x:S):S = (calls.add "mapping"; (f.a*x.sum+f.b*x.size,x.size))
proc composition(f,g:F):F = (calls.add "composition"; (f.a*g.a,f.a*g.b+f.b))
proc id():F = (1,0)
proc index(x:int):int = (calls.add "index" & $x; x)
proc affine(a,b:int):F = (calls.add "affine"; (a,b))
proc run(traced: static bool): (S,seq[string]) =
  var tree = initLazySegTree[S,F](@[(1,1),(2,1),(3,1),(4,1)],op,e,mapping,composition,id)
  calls.setLen(0)
  var answer:S
  when traced:
    when defined(naclTraceDS):
      var log = initExecutionTrace(200)
    traceLazyOperation(log,tree,0,8):
      tree.apply(index(0)..<index(4),affine(2,1))
    traceLazyOperation(log,tree,1,8):
      tree.apply(index(0)..<index(4),affine(1,3))
    traceLazyOperation(log,tree,2,8):
      answer = tree.prod(index(0)..<index(1))
    checkpointOperation(log,2,"sum",answer.sum)
    when defined(naclTraceDS):
      doAssert log.checkpoints.len == 1 and log.checkpoints[0].value == "6"
      doAssert log.events[0].kind == "ds/operation"
      doAssert log.events[^1].parent > 0
      var limited = initExecutionTrace(0)
      traceLazyOperation(limited,tree,0,8):
        discard
      checkpointOperation(limited,0,"sum",answer.sum)
      doAssert limited.omitted == 1 and limited.omittedCheckpoints == 1
  else:
    tree.apply(index(0)..<index(4),affine(2,1))
    tree.apply(index(0)..<index(4),affine(1,3))
    answer = tree.prod(index(0)..<index(1))
  (answer,calls)
let normal = run(false)
let observed = run(true)
doAssert normal == observed
doAssert observed[0].sum == 6
echo observed

# Observation arguments must be omitted when tracing is disabled or the log
# has reached its event cap. The operation must still run once in both cases.
var operations, metadata = 0
proc meta(value:int):int = (inc metadata; value)
var boundedTree = initLazySegTree[S,F](@[(1,1)],op,e,mapping,composition,id)
when defined(naclTraceDS):
  var boundedLog = initExecutionTrace(1)
traceLazyOperation(boundedLog,boundedTree,meta(0),meta(1)):
  inc operations
traceLazyOperation(boundedLog,boundedTree,meta(1),meta(1)):
  inc operations
doAssert operations == 2
when defined(naclTraceDS):
  doAssert metadata == 2
  doAssert boundedLog.limitReached and boundedLog.events.len == 1
else:
  doAssert metadata == 0

when defined(naclTraceDS):
  # A different tree's operations must not enter the active observation.
  var anotherTree = initLazySegTree[S,F](@[(2,1)],op,e,mapping,composition,id)
  var isolatedLog = initExecutionTrace(100)
  traceLazyOperation(isolatedLog,boundedTree,0,8):
    anotherTree.apply(0..<1,(1,3))
  doAssert anotherTree.all_prod().sum == 5
  for event in isolatedLog.events:
    doAssert event.kind in ["ds/operation","ds/snapshot"]
  # A throwing wrapped operation restores the previous observation scope.
  var exceptionLog = initExecutionTrace(100)
  try:
    traceLazyOperation(exceptionLog,boundedTree,0,8):
      raise newException(ValueError,"test")
  except ValueError:
    discard
  let recorded = exceptionLog.events.len
  boundedTree.apply(0..<1,(1,1))
  doAssert exceptionLog.events.len == recorded
