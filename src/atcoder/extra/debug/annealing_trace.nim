when not declared(ATCODER_EXTRA_DEBUG_ANNEALING_TRACE_HPP):
  const ATCODER_EXTRA_DEBUG_ANNEALING_TRACE_HPP* = 1
  when defined(naclTraceGraph) or defined(naclTraceAll):
    import std/[json, tables, math]
    import atcoder/extra/debug/execution_trace
    export execution_trace

    type
      AnnealingCounts = object
        proposals, accepted, improved, worsened, acceptedWorse, bestUpdates: int
        gainSamples: int
        acceptedGain: float
        gainOverflow: bool
      AnnealingTrace* = object
        execution: ExecutionTrace
        every: int
        total: AnnealingCounts
        neighborhoods: OrderedTable[string, AnnealingCounts]

    proc initAnnealingTrace*(limit = 1000; every = 64): AnnealingTrace =
      if every <= 0 or limit < 0:
        raise newException(ValueError, "require positive interval and nonnegative limit")
      result.execution = initExecutionTrace(limit)
      result.every = every

    proc countMove(counts: var AnnealingCounts; accepted, improved, worsened, newBest: bool; gain: float) =
      inc counts.proposals
      if accepted: inc counts.accepted
      if improved: inc counts.improved
      if worsened:
        inc counts.worsened
        if accepted: inc counts.acceptedWorse
      if newBest: inc counts.bestUpdates
      if classify(gain) notin {fcNaN, fcInf, fcNegInf}:
        inc counts.gainSamples
        if accepted and not counts.gainOverflow:
          var sum: float
          when compileOption("infChecks"):
            try: sum = counts.acceptedGain + gain
            except FloatOverflowDefect, FloatUnderflowDefect:
              counts.gainOverflow = true
              return
          else: sum = counts.acceptedGain + gain
          if classify(sum) in {fcNaN, fcInf, fcNegInf}: counts.gainOverflow = true
          else: counts.acceptedGain = sum

    proc observeProposal(log: var AnnealingTrace; neighborhood: string;
        accepted, improved, worsened, newBest: bool; gain: float): bool =
      log.total.countMove(accepted, improved, worsened, newBest, gain)
      if log.execution.events.len < log.execution.limit:
        log.neighborhoods.mgetOrPut(neighborhood, AnnealingCounts()).countMove(
          accepted, improved, worsened, newBest, gain)
      if log.total.proposals != 1 and log.total.proposals mod log.every != 0: return false
      if log.execution.events.len >= log.execution.limit:
        inc log.execution.omitted
        log.execution.limitReached = true
        return false
      true

    proc recordSample[S: SomeNumber](log: var AnnealingTrace;
        elapsedMs: float; current, best: S; temperature: float;
        neighborhood: string; accepted, newBest: bool; source: string) =
      var neighborhoods = newJObject()
      for name, counts in tables.pairs(log.neighborhoods):
        neighborhoods[name] = %*counts
      let payload = %*{"step": log.total.proposals, "elapsedMs": elapsedMs,
        "current": $current, "best": $best, "temperature": $temperature,
        "neighborhood": neighborhood, "accepted": accepted, "newBest": newBest,
        "counts": log.total, "neighborhoods": neighborhoods}
      discard log.execution.appendEvent("anneal/sample", "annealing/sample", "", $payload, source=source, valueHint="text")

    template sampleAnnealing*(log, elapsedMs, current, best, temperature, neighborhood,
        accepted, improved, worsened, newBest: untyped; gain: untyped = NaN) =
      ## The classification is observed once per proposal. Clock and score
      ## expressions are observed only when a sample can be recorded.
      block:
        let traceLog = addr log
        let observedNeighborhood = neighborhood
        let observedAccepted = accepted
        let observedImproved = improved
        let observedWorsened = worsened
        let observedBest = newBest
        if observeProposal(traceLog[], observedNeighborhood, observedAccepted,
            observedImproved, observedWorsened, observedBest, float(gain)):
          recordSample(traceLog[], elapsedMs, current, best, temperature,
            observedNeighborhood, observedAccepted, observedBest,
            instantiationInfo().filename & ":" & $instantiationInfo().line)

    proc canSnapshot(log: var AnnealingTrace): bool =
      if log.execution.events.len < log.execution.limit: return true
      inc log.execution.omitted
      log.execution.limitReached = true
      false

    proc writeAnnealingSnapshot(log: var AnnealingTrace; label, state, source: string) =
      discard log.execution.appendEvent("anneal/snapshot", label, "", state,
        source=source, valueHint="text")

    template annealingSnapshot*(log, label, state: untyped) =
      ## The caller controls frequency and representation. No implicit state copy.
      block:
        let traceLog = addr log
        if canSnapshot(traceLog[]):
          writeAnnealingSnapshot(traceLog[], label, state,
            instantiationInfo().filename & ":" & $instantiationInfo().line)

    proc saveAnnealing*(log: AnnealingTrace; path: string) =
      log.execution.saveExecution(path)

    template traceAnnealingFile*(log, path, limit, every, body: untyped) =
      block:
        var log = initAnnealingTrace(limit, every)
        try:
          body
        finally:
          log.saveAnnealing(path)

    template traceAnnealingFile*(log, body: untyped) =
      traceAnnealingFile(log, "annealing.trace.json", 1000, 64, body)
  else:
    template sampleAnnealing*(log, elapsedMs, current, best, temperature, neighborhood,
        accepted, improved, worsened, newBest: untyped; gain: untyped = NaN) = discard
    template annealingSnapshot*(log, label, state: untyped) = discard
    template traceAnnealingFile*(log, path, limit, every, body: untyped) =
      block: body
    template traceAnnealingFile*(log, body: untyped) =
      block: body
