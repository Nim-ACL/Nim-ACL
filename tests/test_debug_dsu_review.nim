import atcoder/dsu
import atcoder/extra/debug/dsu_trace
when defined(naclTraceDS):
  var log=initExecutionTrace(100)
  var other=initExecutionTrace(100)
let e=initDSU(0)
checkpointDSU(log,e,0)
let one=initDSU(1)
traceDSUOperation(log,one,"singleton"):
  doAssert one.merge(0,0)==0 and one.size(0)==1 and one.same(0,0)
let a=initDSU(4)
let b=initDSU(4)
traceDSUOperation(log,a,"merge"):
  discard a.merge(0,1)
  discard a.merge(2,3)
  discard a.merge(0,2)
traceDSUOperation(other,b,"merge"):
  discard b.merge(3,2)
  discard b.merge(1,0)
  discard b.merge(3,1)
checkpointDSU(log,a,1)
checkpointDSU(other,b,1)
when defined(naclTraceDS):
  doAssert log.checkpoints.len==other.checkpoints.len
  for i,c in log.checkpoints: doAssert c.value==other.checkpoints[i].value
  var before:seq[int]
  for _,v in a.dsuTraceEntries: before.add v
  checkpointDSU(log,a,2)
  var after:seq[int]
  for _,v in a.dsuTraceEntries: after.add v
  doAssert before==after
traceDSUOperation(log,a,"leader 3"):
  doAssert a.leader(3)==a.leader(0)
when defined(naclTraceDS):
  var compressed:seq[int]
  for _,v in a.dsuTraceEntries: compressed.add v
  doAssert compressed[3]==0
echo "DSU review PASS"
