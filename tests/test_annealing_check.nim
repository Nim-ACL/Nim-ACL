import atcoder/extra/debug/annealing_check

type State = object
  x, cache: int
proc calc(s: State): int = s.x*s.x
proc diff(s: State, m: int): int = 2*s.x*m + m*m
proc apply(s: var State,m:int) =
  s.x += m
  s.cache = s.x*s.x
proc undo(s: var State,m:int) = apply(s,-m)
proc snap(s: State): State = s
proc valid(s: State): bool = s.cache == calc(s)
proc badDiff(s: State,m:int): int = diff(s,m)+1
proc badUndo(s: var State,m:int) = s.x-=m
var s=State()
for keep in [true,false]:
  for m in -10..10:
    doAssert checkAnnealingMove(s,m,keep,calc,diff,apply,undo,snap,valid).failure==moveOK
s=State()
doAssert checkAnnealingMove(s,3,false,calc,badDiff,apply,undo,snap,valid).failure==deltaMismatch
s=State()
doAssert checkAnnealingMove(s,3,false,calc,diff,apply,badUndo,snap,valid).failure==invalidUndo
s=State()
doAssert checkAnnealingMove(s,3,false,calc,diff,apply,badUndo,snap).failure==undoStateMismatch
proc highScore(s: State): int = int.high
proc positive(s:State,m:int):int=1
s=State()
doAssert checkAnnealingMove(s,1,true,highScore,positive,apply,undo,snap).failure==scoreOverflow
doAssert s.x==0
proc realScore(s:State):float = calc(s).float/3.0
proc realDiff(s:State,m:int):float = diff(s,m).float/3.0
proc close(a,b:float):bool=abs(a-b)<1e-10
for m in -5..5:
  doAssert checkAnnealingMove(s,m,false,realScore,realDiff,apply,undo,snap,sameScore=close).failure==moveOK
echo "delta, apply/undo, cached state, overflow and tolerance PASS"
