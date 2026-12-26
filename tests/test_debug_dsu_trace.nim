import std/[random,sequtils,options]
import atcoder/dsu
import atcoder/extra/debug/[dsu_trace,stress_test,shrink_case]
type Op = tuple[merge:bool,u,v:int]
proc generate(rng:var Rand):seq[Op] =
  for i in 0..<30: result.add (rng.rand(1)==1,rng.rand(5),rng.rand(5))
proc fast(ops:seq[Op],bad=false):seq[bool] =
  let d=initDSU(6)
  when defined(naclTraceDS):
    var log=initExecutionTrace(100)
  for i,op in ops:
    traceDSUOperation(log,d,$i):
      if op.merge: discard d.merge(op.u,if bad: op.u else: op.v)
      else: result.add d.same(op.u,op.v)
proc reference(ops:seq[Op]):seq[bool] =
  var labels=toSeq(0..<6)
  for op in ops:
    if op.merge:
      let old=labels[op.v]
      let value=labels[op.u]
      for v in labels.mitems:
        if v==old: v=value
    else: result.add labels[op.u]==labels[op.v]
doAssert stressTest(generate,proc(ops:seq[Op]):seq[bool]=fast(ops),reference,500,933).isNone
let seed:seq[Op]= @[(true,0,1),(false,0,1),(true,2,3),(false,0,3),(true,1,2),(false,0,3)]
let shrunk=shrinkSeq(seed,proc(ops:seq[Op]):bool=fast(ops,true)!=reference(ops))
doAssert shrunk.value.len==2
echo "DSU 500 operation sequences, shrink ",seed.len," -> ",shrunk.value.len
