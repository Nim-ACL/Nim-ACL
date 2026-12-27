when not declared(ATCODER_EXTRA_DEBUG_DEBUG_CASE_HPP):
  const ATCODER_EXTRA_DEBUG_DEBUG_CASE_HPP* = 1

  when defined(naclStress):
    import std/[json, jsonutils, monotimes, options, os, random, strutils, times]
    import atcoder/extra/debug/[stress_test, input_shrink]
    export random, stress_test, input_shrink

    proc envInt(name: string, fallback: int): int =
      let value = getEnv(name)
      if value.len == 0: fallback else: parseInt(value)

    proc outcomeJson[O](outcome: TestOutcome[O]): JsonNode =
      if outcome.ok:
        %*{"ok": true, "value": toJson(outcome.value), "display": $outcome.value}
      else:
        %*{"ok": false, "exception": outcome.exceptionName, "message": outcome.message}

    proc debugCase*[I, O](generate: proc(rng: var Rand): I,
        fast, naive: proc(input: I): O,
        valid: proc(input: I): bool = nil,
        simpler: proc(input: I): seq[I] = nil,
        compare: proc(input: I, expected, actual: O): string = nil,
        trials = 1000, seed = 1'i64, maxAttempts = 1000,
        preserveReason = true,
        formatInput: proc(input: I): string = nil) =
      ## Explicit opt-in. Fresh deterministic solvers; no input mutation or
      ## side effects outside solver-owned state. JSON-compatible input/output.
      let count = envInt("NACL_STRESS_TRIALS", trials)
      let randomSeed = int64(envInt("NACL_STRESS_SEED", int(seed)))
      let budget = envInt("NACL_STRESS_ATTEMPTS", maxAttempts)
      if count < 0 or budget < 0:
        raise newException(ValueError, "negative stress limits")
      proc display(input: I): string =
        if formatInput == nil: $input else: formatInput(input)
      proc fastRun(input: I): TestOutcome[O] =
        captureTestOutcome(proc(): O = fast(input))
      proc refRun(input: I): TestOutcome[O] =
        result = captureTestOutcome(proc(): O = naive(input))
        if not result.ok:
          raise newException(ValueError, "oracle exception: " & result.exceptionName & ": " & result.message)
      proc difference(input: I, expected, actual: TestOutcome[O]): string =
        if not actual.ok: return "actual exception " & actual.exceptionName
        if compare == nil: firstDifference(expected.value, actual.value)
        else: compare(input, expected.value, actual.value)
      proc generateChecked(rng: var Rand): I =
        result = generate(rng)
        if valid != nil and not valid(result):
          raise newException(ValueError, "generator produced invalid input")
      let replay = getEnv("NACL_STRESS_REPLAY")
      if replay.len > 0:
        let saved = parseFile(getEnv("NACL_STRESS_REPORT"))
        let input = jsonTo(saved["minimized"]["input"], I)
        if valid != nil and not valid(input):
          raise newException(ValueError, "saved input is invalid")
        let output = if replay == "fast": fastRun(input)
                     elif replay == "naive": refRun(input)
                     else: raise newException(ValueError, "unknown replay side")
        let side = if replay == "fast": "actual" else: "expected"
        let observed = outcomeJson(output)
        if pretty(observed) != pretty(saved["minimized"][side]):
          raise newException(ValueError, "replay output differs from saved result: " &
            pretty(observed) & " vs " & pretty(saved["minimized"][side]))
        writeFile("replay-result.json", pretty(observed) & "\n")
        return
      let started = getMonoTime()
      let found = stressTest(generateChecked, fastRun, refRun,
        count, randomSeed, difference)
      if found.isNone:
        let report = %*{"status": "pass", "seed": randomSeed, "trials": count,
          "elapsedNs": (getMonoTime() - started).inNanoseconds}
        writeFile("stress-report.json", pretty(report) & "\n")
        echo "PASS ", count, " trials, seed ", randomSeed
        return
      let failure = found.get
      proc caseJson(input: I, expected, actual: TestOutcome[O], reason: string): JsonNode =
        %*{"input": toJson(input), "display": display(input),
          "expected": outcomeJson(expected), "actual": outcomeJson(actual), "reason": reason}
      var report = %*{"status": "failure", "seed": randomSeed, "trial": failure.trial,
        "original": caseJson(failure.input, failure.expected, failure.actual, failure.difference)}
      writeFile("stress-report.json", pretty(report) & "\n")
      var history = newJArray()
      proc fails(input: I): bool =
        let expected = refRun(input)
        let actual = fastRun(input)
        let reason = difference(input, expected, actual)
        result = reason.len > 0 and (not preserveReason or reason == failure.difference)
        if result: history.add %*{"input": toJson(input), "reason": reason}
      let minimized = shrinkInput(failure.input, fails, valid, simpler, budget)
      let expected = refRun(minimized.value)
      let actual = fastRun(minimized.value)
      let reason = difference(minimized.value, expected, actual)
      if reason.len == 0 or (preserveReason and reason != failure.difference):
        raise newException(ValueError, "non-deterministic minimized failure")
      report["minimized"] = caseJson(minimized.value, expected, actual, reason)
      report["shrink"] = %*{"attempts": minimized.attempts, "accepted": minimized.accepted,
        "budgetExhausted": minimized.budgetExhausted, "history": history}
      report["elapsedNs"] = %((getMonoTime() - started).inNanoseconds)
      writeFile("stress-report.json", pretty(report) & "\n")
      echo "FAIL trial ", failure.trial, ", seed ", randomSeed, ", ", reason
      echo "Input: ", display(minimized.value)
      echo "Expected: ", pretty(outcomeJson(expected)), "\nActual: ", pretty(outcomeJson(actual))
