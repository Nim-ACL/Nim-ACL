when defined(naclStress):
  import atcoder/extra/debug/annealing_debug_case
  type State = tuple[x,cache:int]
  proc makeState(i:int):State=(i,i*i)
  proc score(s:State):int=s.x*s.x
  proc claim(s:State):int=s.cache
  proc diff(s:State,m:int):int=2*s.x*m+m*m
  proc apply(s:var State,m:int)= (s.x+=m;s.cache=score(s))
  proc undo(s:var State,m:int)=apply(s,-m)
  proc applied(s:var State,m:int):State =
    result=s
    apply(s,m)
  proc restore(s:var State,t:State)=s=t
  proc snap(s:State):State=s
  proc generate(rng:var Rand):AnnealingInput[int,int] =
    result.initial=rng.rand(-5..5)
    for i in 0..<rng.rand(1..20):result.operations.add (rng.rand(-5..5),rng.rand(1)==1)
  when defined(naclTestFused):
    debugAnnealingAppliedCase(generate,makeState,score,claim,applied,restore,snap,trials=100)
  else:
    debugAnnealingCase(generate,makeState,score,diff,apply,undo,snap,trials=100)
else:
  echo "registration disabled"
