when not declared(ATCODER_EXTRA_DEBUG_ANNEALING_DEBUG_CASE_HPP):
  const ATCODER_EXTRA_DEBUG_ANNEALING_DEBUG_CASE_HPP* = 1
  when defined(naclStress):
    import atcoder/extra/debug/[annealing_check, debug_case]
    export annealing_check, debug_case

    type
      AnnealingOperation*[M] = tuple[move: M, keep: bool]
      AnnealingInput*[I, M] = tuple[initial: I, operations: seq[AnnealingOperation[M]]]

    proc debugAnnealingCase*[I, M, State, Snapshot; S: SomeNumber](
        generate: proc(rng: var Rand): AnnealingInput[I, M];
        makeState: proc(initial: I): State;
        calcScore: proc(state: State): S;
        calcDiff: proc(state: State, move: M): S;
        apply, undo: proc(state: var State, move: M);
        snapshot: proc(state: State): Snapshot;
        validState: proc(state: State): bool = nil;
        validInput: proc(input: AnnealingInput[I, M]): bool = nil;
        simpler: proc(input: AnnealingInput[I, M]): seq[AnnealingInput[I, M]] = nil;
        sameScore: proc(expected, actual: S): bool = nil;
        sameState: proc(expected, actual: Snapshot): bool = nil;
        trials = 1000; seed = 1'i64; maxAttempts = 1000) =
      ## The normal search loop is not involved. Each replay gets a fresh state.
      type Report = tuple[step: int, check: MoveCheck[S]]
      proc fast(input: AnnealingInput[I, M]): Report =
        var state = makeState(input.initial)
        for step, op in input.operations:
          let check = checkAnnealingMove(state, op.move, op.keep, calcScore,
            calcDiff, apply, undo, snapshot, validState, sameScore, sameState)
          if check.failure != moveOK: return (step, check)
      proc oracle(input: AnnealingInput[I, M]): Report = discard
      proc compare(input: AnnealingInput[I, M]; expected, actual: Report): string =
        if actual.check.failure != moveOK: $actual.check.failure else: ""
      debugCase(generate, fast, oracle, valid=validInput, simpler=simpler,
        compare=compare, trials=trials, seed=seed, maxAttempts=maxAttempts)

    proc debugAnnealingAppliedCase*[I, M, State, Token, Snapshot; S: SomeNumber](
        generate: proc(rng: var Rand): AnnealingInput[I, M];
        makeState: proc(initial: I): State;
        calcScore, claimedScore: proc(state: State): S;
        apply: proc(state: var State, move: M): Token;
        undo: proc(state: var State, token: Token);
        snapshot: proc(state: State): Snapshot;
        validState: proc(state: State): bool = nil;
        validInput: proc(input: AnnealingInput[I, M]): bool = nil;
        simpler: proc(input: AnnealingInput[I, M]): seq[AnnealingInput[I, M]] = nil;
        sameScore: proc(expected, actual: S): bool = nil;
        sameState: proc(expected, actual: Snapshot): bool = nil;
        trials = 1000; seed = 1'i64; maxAttempts = 1000) =
      ## In-place proposals that already update a cached score need no
      ## separately exposed calcDiff. The undo token is owned by the caller.
      type Report = tuple[step: int, check: AppliedMoveCheck[S]]
      proc fast(input: AnnealingInput[I, M]): Report =
        var state = makeState(input.initial)
        for step, op in input.operations:
          let check = checkAnnealingAppliedMove(state, op.move, op.keep,
            calcScore, claimedScore, apply, undo, snapshot, validState, sameScore, sameState)
          if check.failure != moveOK: return (step, check)
      proc oracle(input: AnnealingInput[I, M]): Report = discard
      proc compare(input: AnnealingInput[I, M]; expected, actual: Report): string =
        if actual.check.failure != moveOK: $actual.check.failure else: ""
      debugCase(generate, fast, oracle, valid=validInput, simpler=simpler,
        compare=compare, trials=trials, seed=seed, maxAttempts=maxAttempts)
