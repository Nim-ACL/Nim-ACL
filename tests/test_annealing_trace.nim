import std/[random, os]
import atcoder/extra/heuristic/annealing
import atcoder/extra/debug/annealing_trace
var rng=initRand(7)
var sampleCalls=0
proc elapsed(): float =
  inc sampleCalls
  sampleCalls.float
var score=initAnnealingScore(0, maximize)
var reference=initAnnealingScore(0,maximize)
var refRng=initRand(7)
let schedule=initAnnealingSchedule(5.0,0.125)
traceAnnealingFile(log,"annealing-test.trace.json",8,4):
  for i in 0..<128:
    let temp=schedule.temperatureAt(i.float/127)
    let before=score.current
    let proposed=before+rng.rand(-3..3)
    let decision=score.consider(proposed,temp,rng)
    let other=reference.current+refRng.rand(-3..3)
    doAssert proposed==other
    doAssert reference.consider(other,temp,refRng)==decision
    sampleAnnealing(log,elapsed(),score.current,score.best,temp,"swap",decision!=rejected,
      proposed>before,proposed<before,decision==newBest,gain=float(proposed-before))
    if decision==newBest: annealingSnapshot(log,"best",$score.best)
doAssert score.current==reference.current and score.best==reference.best and rng.next==refRng.next
when defined(naclTraceGraph) or defined(naclTraceAll):
  import std/json
  let payload=parseFile("annealing-test.trace.json")
  doAssert payload["events"].len==8 and payload["omitted"].getInt>0
  doAssert sampleCalls>0 and sampleCalls<=8
  let first=parseJson(payload["events"][0]["after"].getStr)
  doAssert first["step"].getInt==1 and first["counts"]["proposals"].getInt==1 and first["counts"]["gainSamples"].getInt==1
else:
  doAssert sampleCalls==0 and not fileExists("annealing-test.trace.json")
echo "sampling, cap, zero disabled observation, RNG and score parity PASS"
