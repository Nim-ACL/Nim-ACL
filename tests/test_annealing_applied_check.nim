import atcoder/extra/debug/annealing_check

type State = tuple[x, cache: int]
var applyCalls, undoCalls: int
proc calc(s: State): int=s.x*s.x
proc claim(s: State): int=s.cache
proc apply(s: var State; move: int): State =
  inc applyCalls
  result=s
  s.x+=move
  s.cache=calc(s)
proc undo(s: var State; token: State) =
  inc undoCalls
  s=token
proc snapshot(s: State): State=s
proc badApply(s: var State; move: int): State =
  result=apply(s,move)
  inc s.cache
proc badUndo(s: var State; token: State) =
  undo(s,token)
  inc s.cache
var s:State=(0,0)
doAssert checkAnnealingAppliedMove(s,3,true,calc,claim,apply,undo,snapshot).failure==moveOK
doAssert s==(3,9) and applyCalls==1 and undoCalls==0
doAssert checkAnnealingAppliedMove(s,-1,false,calc,claim,apply,undo,snapshot).failure==moveOK
doAssert s==(3,9) and applyCalls==2 and undoCalls==1
doAssert checkAnnealingAppliedMove(s,1,true,calc,claim,badApply,undo,snapshot).failure==deltaMismatch
doAssert applyCalls==3 and undoCalls==1
s=(3,9)
let rejected=checkAnnealingAppliedMove(s,1,false,calc,claim,apply,badUndo,snapshot)
doAssert rejected.failure==cachedScoreMismatch and rejected.restored==9 and rejected.restoredClaimed==10
doAssert applyCalls==4 and undoCalls==2
let invalid=checkAnnealingAppliedMove(s,1,true,calc,claim,apply,undo,snapshot)
doAssert invalid.failure==cachedScoreMismatch and invalid.before==9 and invalid.beforeClaimed==10
doAssert applyCalls==4 and undoCalls==2
echo "fused proposal: single apply/undo, full-score and cache checks PASS"
