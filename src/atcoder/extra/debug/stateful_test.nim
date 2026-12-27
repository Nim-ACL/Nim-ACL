when not declared(ATCODER_EXTRA_DEBUG_STATEFUL_TEST_HPP):
  const ATCODER_EXTRA_DEBUG_STATEFUL_TEST_HPP* = 1
  import std/[json, options, random]
  import atcoder/extra/debug/[stress_test, shrink_case]
  export stress_test, shrink_case

  type
    OperationDifference* = object
      step*: int
      reason*: string
    OperationFailure*[Op, Value] = object
      original*: StressFailure[seq[Op], seq[Value]]
      minimized*: ShrinkResult[seq[Op]]
      expected*, actual*: seq[Value]
      first*: OperationDifference

  proc firstOperationDifference*[Value](expected, actual: seq[Value],
      compare: proc(expected, actual: Value): string = nil): OperationDifference =
    for i in 0..<min(expected.len, actual.len):
      let reason = if compare == nil: firstDifference(expected[i], actual[i])
                   else: compare(expected[i], actual[i])
      if reason.len != 0:
        return OperationDifference(step: i, reason: reason)
    if expected.len != actual.len:
      return OperationDifference(step: min(expected.len, actual.len), reason: "length")
    OperationDifference(step: -1)

  proc stressOperations*[Op, Value](generate: proc(rng: var Rand): seq[Op],
      fast, reference: proc(input: seq[Op]): seq[Value],
      valid: proc(input: seq[Op]): bool = nil,
      simpler: proc(value: Op): seq[Op] = nil,
      compare: proc(expected, actual: Value): string = nil,
      trials = 1000, seed = 1'i64, maxAttempts = 1000,
      preserveReason = true, failurePath = ""): Option[OperationFailure[Op, Value]] =
    ## A fresh deterministic execution per input; one logical value per operation.
    ## The validator must reject invalid sequences before they reach either solver.
    ## By default shrinking preserves the first mismatch's comparison reason.
    proc checkedRun(input: seq[Op], run: proc(input: seq[Op]): seq[Value]): seq[Value] =
      if valid != nil and not valid(input):
        raise newException(ValueError, "invalid operation sequence")
      result = run(input)
      if result.len != input.len:
        raise newException(ValueError, "expected one logical value per operation")
    proc fastRun(input: seq[Op]): seq[Value] = checkedRun(input, fast)
    proc refRun(input: seq[Op]): seq[Value] = checkedRun(input, reference)
    proc compareRun(input: seq[Op], expected, actual: seq[Value]): string =
      let difference = firstOperationDifference(expected, actual, compare)
      if difference.step >= 0:
        result = "operation[" & $difference.step & "]: " & difference.reason
    let found = stressTest(generate, fastRun, refRun, trials, seed, compareRun,
      "stateful operations", failurePath)
    if found.isNone: return
    let original = found.get
    let first = firstOperationDifference(original.expected, original.actual, compare)
    proc fails(input: seq[Op]): bool =
      let expected = refRun(input)
      let actual = fastRun(input)
      let difference = firstOperationDifference(expected, actual, compare)
      difference.step >= 0 and (not preserveReason or difference.reason == first.reason)
    let minimized = shrinkSeq(original.input, fails, valid, simpler, maxAttempts)
    let expected = refRun(minimized.value)
    let actual = fastRun(minimized.value)
    let difference = firstOperationDifference(expected, actual, compare)
    doAssert difference.step >= 0
    if failurePath.len > 0:
      writeFile(failurePath & ".minimized.json", pretty(%*{
        "seed": seed, "trial": original.trial, "input": $minimized.value,
        "expected": $expected, "actual": $actual,
        "firstStep": difference.step, "reason": difference.reason,
        "attempts": minimized.attempts, "accepted": minimized.accepted,
        "budgetExhausted": minimized.budgetExhausted}) & "\n")
    result = some(OperationFailure[Op, Value](original: original, minimized: minimized,
      expected: expected, actual: actual, first: difference))

  when defined(naclTraceDS) or defined(naclTraceAll) or defined(naclTraceDP) or defined(naclTraceGraph) or defined(naclTraceRecursion) or defined(naclTraceMemo):
    import atcoder/extra/debug/execution_trace
    export execution_trace

    proc checkpointOperationValue*(trace: var ExecutionTrace, step: int, key, value: string) =
      ## Explicitly supplied display value. The event is an observation, not
      ## an inferred internal cause.
      let event = trace.appendEvent("state/result", key, "", value)
      if event > 0:
        trace.checkpoints.add ExecutionCheckpoint(step: step, event: event,
          key: key, value: value, physicalKey: key, sourceVersion: event)
      else:
        inc trace.omittedCheckpoints

    proc saveOperationReplay*[Op, Value](failure: OperationFailure[Op, Value],
        replayFast, replayReference: proc(input: seq[Op], trace: var ExecutionTrace): seq[Value],
        fastPath, referencePath: string, limit = 4000,
        compare: proc(expected, actual: Value): string = nil) =
      ## Replays can use any trace adapter and mark corresponding logical
      ## operations with checkpointOperationValue. Verify replay consistency
      ## before saving; don't fabricate provenance or compare internal states.
      var fastTrace = initExecutionTrace(limit)
      var refTrace = initExecutionTrace(limit)
      let actual = replayFast(failure.minimized.value, fastTrace)
      let expected = replayReference(failure.minimized.value, refTrace)
      if firstOperationDifference(failure.actual, actual, compare).step >= 0 or
          firstOperationDifference(failure.expected, expected, compare).step >= 0:
        raise newException(ValueError, "replay does not match minimized failure")
      fastTrace.saveExecution(fastPath)
      refTrace.saveExecution(referencePath)
  else:
    template checkpointOperationValue*(trace, step, key, value: untyped) = discard
