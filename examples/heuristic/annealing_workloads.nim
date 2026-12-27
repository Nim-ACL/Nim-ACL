## Three small optimization workloads for local annealing development.
## Route: cyclic visiting order. Grid: unary and adjacent-cell costs.
## Assignment: balance three groups by minimizing squared loads.
import std/[random, os, times, monotimes, strutils]
import atcoder/extra/heuristic/annealing
import atcoder/extra/debug/annealing_trace
when defined(naclStress):
  import atcoder/extra/debug/[debug_case, annealing_check]

const problemKind {.intdefine.} = 0  # 0 route, 1 grid, 2 grouping
const width = 4

type
  State = object
    kind: int
    values: seq[int]
    loads: array[3,int]
  Move = tuple[i,j,old:int]
  Proposal = tuple[i,j:int,keep:bool]
  Input = tuple[n:int, proposals:seq[Proposal]]

proc weight(i:int):int = 1+(i*7 mod 13)
proc distance(a,b:int):int = abs((a*7 mod 19)-(b*7 mod 19)) + abs((a*11 mod 23)-(b*11 mod 23))
proc adjacent(i,j,n:int):bool = (abs(i-j)==1 and i div width==j div width) or abs(i-j)==width
proc initial(n:int):State =
  result.kind=problemKind
  result.values=newSeq[int](n)
  for i in 0..<n:
    if problemKind==0: result.values[i]=i
    elif problemKind==2:
      result.values[i]=i mod 3
      result.loads[i mod 3]+=weight(i)
proc snapshot(s:State):State =
  result.kind=s.kind
  result.loads=s.loads
  result.values=newSeq[int](s.values.len)
  for i,x in s.values:result.values[i]=x
proc score(s:State):int =
  let n=s.values.len
  case s.kind
  of 0:
    for i in 0..<n:result+=distance(s.values[i],s.values[(i+1) mod n])
  of 1:
    for i in 0..<n:
      if s.values[i]!=(i mod 3==0).int:result+=weight(i)
      for j in i+1..<n:
        if adjacent(i,j,n) and s.values[i]!=s.values[j]:result+=2
  else:
    var sums:array[3,int]
    for i,g in s.values:sums[g]+=weight(i)
    for v in sums:result+=v*v
proc delta(s:State,m:Move):int =
  let (i,j,old)=m
  let n=s.values.len
  case s.kind
  of 0:
    proc at(k:int):int =
      if k==i:s.values[j] elif k==j:s.values[i] else:s.values[k]
    let edges=[(i+n-1) mod n,i,(j+n-1) mod n,j]
    for k,e in edges:
      var duplicate=false
      for z in 0..<k:
        if edges[z]==e:duplicate=true
      if duplicate:continue
      let next=(e+1) mod n
      result+=distance(at(e),at(next))-distance(s.values[e],s.values[next])
  of 1:
    let x=s.values[i]
    result=if x==(i mod 3==0).int:weight(i) else: -weight(i)
    for k in [i-1,i+1,i-width,i+width]:
      if k>=0 and k<n and adjacent(i,k,n):
        result+= (if s.values[k]==x:2 else: -2)
  else:
    if old!=j:
      let a=s.loads[old];let b=s.loads[j];let w=weight(i)
      result=(a-w)*(a-w)+(b+w)*(b+w)-a*a-b*b
  when defined(ahcBugDiff):
    if i==0:inc result
proc apply(s:var State,m:Move) =
  case s.kind
  of 0:swap(s.values[m.i],s.values[m.j])
  of 1:s.values[m.i]=1-s.values[m.i]
  else:
    if m.old!=m.j:
      s.loads[m.old]-=weight(m.i)
      when not defined(ahcBugCache):s.loads[m.j]+=weight(m.i)
      s.values[m.i]=m.j
proc undo(s:var State,m:Move) =
  when defined(ahcBugUndo):
    if m.i==0:return
  if s.kind==2:apply(s,(m.i,m.old,m.j))
  else:apply(s,m)
proc valid(s:State):bool =
  case s.kind
  of 0:
    var seen=newSeq[bool](s.values.len)
    for x in s.values:
      if x<0 or x>=seen.len or seen[x]:return false
      seen[x]=true
  of 1:
    for x in s.values:
      if x notin 0..1:return false
  else:
    var sums:array[3,int]
    for i,g in s.values:
      if g notin 0..2:return false
      sums[g]+=weight(i)
    if sums!=s.loads:return false
  true
proc asMove(s:State,i,j:int):Move = (i,j,s.values[i])
proc makeProposal(rng:var Rand,n:int):Proposal =
  (rng.rand(n-1),rng.rand(if problemKind==2:2 else:n-1),rng.rand(1)==1)

when defined(naclStress):
  proc generate(rng:var Rand):Input =
    result.n=rng.rand(2..24)
    for i in 0..<rng.rand(5..40):result.proposals.add makeProposal(rng,result.n)
  proc validInput(x:Input):bool =
    if x.n<2 or x.n>24:return false
    for m in x.proposals:
      if m.i notin 0..<x.n or m.j notin 0..(if problemKind==2:2 else:x.n-1):return false
    true
  proc fast(x:Input):tuple[failure:MoveFailure,step:int,before,delta,predicted,observed,restored:int] =
    var s=initial(x.n)
    for i,p in x.proposals:
      let v=checkAnnealingMove(s,s.asMove(p.i,p.j),p.keep,score,delta,apply,undo,snapshot,valid)
      if v.failure!=moveOK:return (v.failure,i,v.before,v.delta,v.predicted,v.observed,v.restored)
  proc oracle(x:Input):tuple[failure:MoveFailure,step:int,before,delta,predicted,observed,restored:int] = discard
  proc compare(x:Input; expected,actual:tuple[failure:MoveFailure,step:int,before,delta,predicted,observed,restored:int]):string =
    if actual.failure!=moveOK: $actual.failure else: ""
  debugCase(generate,fast,oracle,valid=validInput,compare=compare,trials=500)
else:
  proc solve(steps:int,seed:int64,manual:bool):tuple[best,current:int,values:seq[int],draw:uint64] =
    var s=initial(20)
    var rng=initRand(seed)
    var b=initIterationBudget(steps)
    let schedule=initAnnealingSchedule(30.0,0.25)
    var scores=initAnnealingScore(score(s),minimize)
    var bestState=snapshot(s)
    var current=scores.current
    var best=current
    let started=getMonoTime()
    traceAnnealingFile(log,"annealing.trace.json",2000,128):
      while b.nextStep():
        let p=makeProposal(rng,s.values.len)
        let m=asMove(s,p.i,p.j)
        let d=delta(s,m)
        let before=current
        let proposed=current+d
        let t=if manual:geometricTemperature(30.0,0.25,b.progress) else:schedule.temperatureAt(b.progress)
        var decision:AnnealingDecision
        if manual:
          if acceptsTransition(current,proposed,minimize,t,rng):
            current=proposed
            if proposed<best:best=proposed;decision=newBest
            else:decision=accepted
          else:decision=rejected
        else:
          decision=scores.consider(proposed,t,rng)
          current=scores.current;best=scores.best
        if decision!=rejected:
          apply(s,m)
          if decision==newBest:
            bestState=snapshot(s)
            annealingSnapshot(log,"best state",$s.values)
        sampleAnnealing(log,(getMonoTime()-started).inNanoseconds.float/1e6,current,best,t,
          (if problemKind==0:"swap" elif problemKind==1:"flip" else:"move"),
          decision!=rejected,proposed<before,proposed>before,decision==newBest,gain=float(-d))
    doAssert score(s)==current and score(bestState)==best and valid(s)
    (best,current,bestState.values,rng.next)
  let steps=if paramCount()>0:parseInt(paramStr(1)) else:4096
  let seed=if paramCount()>1:parseBiggestInt(paramStr(2)) else:42'i64
  let manual=paramCount()>2 and paramStr(3)=="manual"
  echo solve(steps,seed,manual)
