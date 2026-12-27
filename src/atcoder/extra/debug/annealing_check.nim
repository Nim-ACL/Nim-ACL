when not declared(ATCODER_EXTRA_DEBUG_ANNEALING_CHECK_HPP):
  const ATCODER_EXTRA_DEBUG_ANNEALING_CHECK_HPP* = 1
  import std/math

  type
    MoveFailure* = enum
      moveOK, invalidBefore, scoreOverflow, deltaMismatch, invalidAfter,
      undoScoreMismatch, undoStateMismatch, invalidUndo, cachedScoreMismatch
    MoveCheck*[S: SomeNumber] = object
      failure*: MoveFailure
      before*, delta*, predicted*, observed*, restored*: S

  proc checkedScoreAdd[S: SomeNumber](a, b: S; sum: var S): bool =
    when S is SomeUnsignedInt:
      if a > S.high - b: return false
      sum = a + b
    elif S is SomeSignedInt:
      if (b > 0 and a > S.high - b) or (b < 0 and a < S.low - b): return false
      sum = a + b
    else:
      if classify(a) in {fcNaN, fcInf, fcNegInf} or
          classify(b) in {fcNaN, fcInf, fcNegInf}: return false
      when compileOption("infChecks"):
        try: sum = a + b
        except FloatOverflowDefect, FloatUnderflowDefect: return false
      else: sum = a + b
      if classify(sum) in {fcNaN, fcInf, fcNegInf}: return false
    true

  proc checkAnnealingMove*[State, Move, Snapshot; S: SomeNumber](state: var State;
      move: Move; keep: bool;
      calcScore: proc(state: State): S;
      calcDiff: proc(state: State, move: Move): S;
      apply, undo: proc(state: var State, move: Move);
      snapshot: proc(state: State): Snapshot;
      valid: proc(state: State): bool = nil;
      sameScore: proc(expected, actual: S): bool = nil;
      sameState: proc(expected, actual: Snapshot): bool = nil): MoveCheck[S] =
    ## Explicit offline validation. The caller owns a fresh state and must
    ## generate valid moves. For a rejected move, snapshot must be independent
    ## (including any cache that affects subsequent operations).
    ## Returns the first failing property; discard the state on failure.
    template equalScore(a, b: S): bool =
      if sameScore != nil: sameScore(a, b) else: a == b
    if valid != nil and not valid(state):
      result.failure = invalidBefore
      return
    result.before = calcScore(state)
    result.delta = calcDiff(state, move)
    if not checkedScoreAdd(result.before, result.delta, result.predicted):
      result.failure = scoreOverflow
      return
    var original: Snapshot
    if not keep: original = snapshot(state)
    apply(state, move)
    if valid != nil and not valid(state):
      result.failure = invalidAfter
      return
    result.observed = calcScore(state)
    if not equalScore(result.predicted, result.observed):
      result.failure = deltaMismatch
      return
    if keep: return
    undo(state, move)
    if valid != nil and not valid(state):
      result.failure = invalidUndo
      return
    result.restored = calcScore(state)
    if not equalScore(result.before, result.restored):
      result.failure = undoScoreMismatch
      return
    let restored = snapshot(state)
    let equal = if sameState != nil: sameState(original, restored) else: original == restored
    if not equal:
      result.failure = undoStateMismatch
      return

  type AppliedMoveCheck*[S: SomeNumber] = object
    failure*: MoveFailure
    before*, beforeClaimed*, claimed*, observed*, restored*, restoredClaimed*: S

  proc checkAnnealingAppliedMove*[State, Move, Token, Snapshot; S: SomeNumber](
      state: var State; move: Move; keep: bool;
      calcScore, claimedScore: proc(state: State): S;
      apply: proc(state: var State, move: Move): Token;
      undo: proc(state: var State, token: Token);
      snapshot: proc(state: State): Snapshot;
      valid: proc(state: State): bool = nil;
      sameScore: proc(expected, actual: S): bool = nil;
      sameState: proc(expected, actual: Snapshot): bool = nil): AppliedMoveCheck[S] =
    ## Fused in-place proposal: apply once, compare its claimed score with the
    ## independent oracle, then undo once if rejected. No invented pre-delta.
    template equalScore(a, b: S): bool =
      if sameScore != nil: sameScore(a, b) else: a == b
    if valid != nil and not valid(state):
      result.failure = invalidBefore
      return
    result.before = calcScore(state)
    result.beforeClaimed = claimedScore(state)
    if not equalScore(result.before, result.beforeClaimed):
      result.failure = cachedScoreMismatch
      return
    var original: Snapshot
    if not keep: original = snapshot(state)
    let token = apply(state, move)
    if valid != nil and not valid(state):
      result.failure = invalidAfter
      return
    result.claimed = claimedScore(state)
    result.observed = calcScore(state)
    if not equalScore(result.claimed, result.observed):
      result.failure = deltaMismatch
      return
    if keep: return
    undo(state, token)
    if valid != nil and not valid(state):
      result.failure = invalidUndo
      return
    result.restored = calcScore(state)
    if not equalScore(result.before, result.restored):
      result.failure = undoScoreMismatch
      return
    result.restoredClaimed = claimedScore(state)
    if not equalScore(result.restored, result.restoredClaimed):
      result.failure = cachedScoreMismatch
      return
    let restored = snapshot(state)
    let equal = if sameState != nil: sameState(original, restored) else: original == restored
    if not equal: result.failure = undoStateMismatch
