import std/[random,strutils,times,monotimes]
import atcoder/extra/heuristic/[acceptance,budget,temperature]

type
  Instance = object
    want: string
    unary, edge: seq[int64]
  Neighborhood = enum flipOne, shortMixed, intervalMixed, staged
  Result = object
    score: int64
    best: seq[bool]
    attempts, accepted, improvements: array[3,int]
    bestNs: int64

proc unaryCost(p:Instance,s:openArray[bool],i:int):int64 =
  if s[i] == (p.want[i]=='1'): 0'i64 else: p.unary[i]

proc boundaryCost(p:Instance,s:openArray[bool],i:int):int64 =
  if i<0 or i>=s.high or s[i]==s[i+1]: 0'i64 else: p.edge[i]

proc score(p:Instance,s:openArray[bool]):int64 =
  for i in 0..<s.len:
    result += p.unaryCost(s,i) + p.boundaryCost(s,i)

proc choose(rng:var Rand,mode:Neighborhood,phase:float):tuple[group,span:int] =
  let draw=rng.rand(99)
  case mode
  of flipOne: (0,1)
  of shortMixed:
    if draw<75: (0,1) else: (1,2)
  of intervalMixed:
    if draw<60: (0,1)
    elif draw<80: (1,2)
    else: (2,rng.rand(3..21))
  of staged:
    if draw<(if phase<0.65: 45 else: 85): (0,1)
    elif draw<(if phase<0.65: 68 else: 97): (1,2)
    else: (2,rng.rand(3..21))

proc solve(p:Instance,mode:Neighborhood,ms:int,seed:int):Result =
  var rng=initRand(seed)
  var current=newSeq[bool](p.want.len)
  result.best=newSeq[bool](current.len)
  var currentScore=p.score(current)
  result.score=currentScore
  let started=getMonoTime()
  var limit=initTimeBudget(ms,checkEvery=1)
  while limit.nextStep():
    let phase=limit.progress()
    let (group, span)=rng.choose(mode,phase)
    let width=min(span,current.len)
    let first=rng.rand(current.len-width)
    let last=first+width-1
    inc result.attempts[group]
    var change=0'i64
    for i in first..last:
      change += p.unary[i]-2*p.unaryCost(current,i)
    for i in [first-1,last]:
      if i>=0 and i<current.high:
        change += p.edge[i]-2*p.boundaryCost(current,i)
    let proposed=currentScore+change
    if acceptsTransition(currentScore,proposed,minimize,geometricTemperature(20.0,0.25,phase),rng):
      inc result.accepted[group]
      if change<0: inc result.improvements[group]
      for i in first..last: current[i]=not current[i]
      currentScore=proposed
      if currentScore<result.score:
        result.score=currentScore
        result.bestNs=(getMonoTime()-started).inNanoseconds
        for i in 0..<current.len: result.best[i]=current[i]
  doAssert result.score==p.score(result.best)

proc readWeights():seq[int64] =
  for x in stdin.readLine.splitWhitespace: result.add(x.parseBiggestInt)

let header=stdin.readLine.splitWhitespace
let p=Instance(want:stdin.readLine,unary:readWeights(),edge:readWeights())
let started=getMonoTime()
let value=p.solve(parseEnum[Neighborhood](header[0]),header[1].parseInt,header[2].parseInt)
let elapsed=(getMonoTime()-started).inNanoseconds
echo value.score
for bit in value.best: stdout.write(if bit: '1' else: '0')
echo ""
echo elapsed," ",value.bestNs
for group in 0..2:
  echo value.attempts[group]," ",value.accepted[group]," ",value.improvements[group]
