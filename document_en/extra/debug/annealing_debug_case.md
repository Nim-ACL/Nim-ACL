# Stress-testing a handwritten annealing loop

In a `when defined(naclStress):` block, import `atcoder/extra/debug/annealing_debug_case` and register the existing score, delta, apply, undo and independent snapshot functions. The normal search loop, temperature schedule, acceptance test and RNG stay under the application's control. Guard the existing stdin-reading `main()` against the stress build if necessary.

```nim
when defined(naclStress):
  import atcoder/extra/debug/annealing_debug_case
  type State = int
  proc makeState(i: int): State = i
  proc score(s: State): int = s*s
  proc delta(s: State, m: int): int = 2*s*m+m*m
  proc apply(s: var State, m: int) = s+=m
  proc undo(s: var State, m: int) = s-=m
  proc snapshot(s: State): State = s
  proc generate(rng: var Rand): AnnealingInput[int,int] =
    result.initial = rng.rand(-10..10)
    for i in 0..<20:
      result.operations.add((rng.rand(-10..10), rng.rand(1)==1))
  debugAnnealingCase(generate, makeState, score, delta, apply, undo, snapshot)
```

Use a JSON-roundtrippable initial-state parameter and operation list including keep/undo decisions. `makeState` must build an independent state for each replay. Delta is after minus before. `validState` checks caches and other invariants, `validInput` checks constraints after generation and shrinking, and `simpler` can supply problem-specific shrinking. `sameScore` and `sameState` customize comparisons. Use an independently owned snapshot.

For fused proposals that already update a cached score using an optimized delta, use `debugAnnealingAppliedCase(generate, makeState, calcScore, claimedScore, apply, undo, snapshot, ...)`. Apply returns an undo token. The cached score is compared with the independent full score before the operation, after it, and after rejection/undo. A fused proposal is invoked exactly once. The original exploration is never run by the checker; record seeds or deterministic proposal parameters for replay.

Both entry points use the existing `debugCase` pipeline (`,s`, seeds, typed shrinking, replay, and comparison HTML). Neither imports the annealing search library.
