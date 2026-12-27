when not declared(ATCODER_EXTRA_DEBUG_ANNEALING_PROFILE_HPP):
  const ATCODER_EXTRA_DEBUG_ANNEALING_PROFILE_HPP* = 1
  when defined(naclAnnealingProfile):
    import std/[json, math]

    type
      NeighborhoodStats = object
        trials, feasible, accepted, improving, worsening, acceptedImproving,
          acceptedWorsening, bestUpdates, gainSamples, bestGainSamples: int
        netGain, bestGain: float
        gainOverflow, bestGainOverflow: bool
        wallSamples, cpuSamples, wallGainSamples, cpuGainSamples: int
        wallNs, cpuNs, wallSampleGain, cpuSampleGain: float
        wallOverflow, cpuOverflow, wallGainOverflow, cpuGainOverflow: bool
        histogram: array[8, int]
      AnnealingProfile* = object
        names: seq[string]
        stages: int
        cells: seq[NeighborhoodStats]

    proc initAnnealingProfile*(names: openArray[string]; stages = 10): AnnealingProfile =
      if stages <= 0 or names.len == 0 or names.len > int.high div stages:
        raise newException(ValueError, "invalid neighborhood/stage count")
      for i, name in names:
        if name.len == 0: raise newException(ValueError, "empty neighborhood name")
        for j in 0..<i:
          if names[j] == name: raise newException(ValueError, "duplicate neighborhood name")
      result.names = @names
      result.stages = stages
      result.cells = newSeq[NeighborhoodStats](names.len * stages)

    proc finite(x: float): bool {.inline.} = classify(x) notin {fcNaN, fcInf, fcNegInf}

    proc addFinite(sum: var float; value: float; overflow: var bool) =
      if overflow: return
      var next: float
      when compileOption("infChecks"):
        try: next = sum + value
        except FloatOverflowDefect, FloatUnderflowDefect:
          overflow = true
          return
      else: next = sum + value
      if finite(next): sum = next
      else: overflow = true

    proc observe(profile: var AnnealingProfile; stage, neighborhood: int;
        feasible, accepted, newBest: bool; gain, bestGain: float; wallNs, cpuNs: float) =
      ## Gain is positive for improvement in either optimization direction.
      ## The caller supplies already evaluated values; no timer or RNG is used here.
      if stage notin 0..<profile.stages or neighborhood notin 0..<profile.names.len:
        raise newException(ValueError, "profile index out of range")
      if (accepted and not feasible) or (newBest and not feasible):
        raise newException(ValueError, "invalid outcome")
      let p = addr profile.cells[stage * profile.names.len + neighborhood]
      inc p[].trials
      if feasible: inc p[].feasible
      if accepted: inc p[].accepted
      if newBest: inc p[].bestUpdates
      if feasible and finite(gain):
        inc p[].gainSamples
        if gain > 0:
          inc p[].improving
          if accepted: inc p[].acceptedImproving
        elif gain < 0:
          inc p[].worsening
          if accepted: inc p[].acceptedWorsening
        let bin = if gain < -100: 0 elif gain < -10: 1 elif gain < 0: 2
                  elif gain == 0: 3 elif gain <= 10: 4 elif gain <= 100: 5
                  elif gain <= 1000: 6 else: 7
        inc p[].histogram[bin]
        if accepted: addFinite(p[].netGain, gain, p[].gainOverflow)
      if newBest and finite(bestGain) and bestGain >= 0:
        inc p[].bestGainSamples
        addFinite(p[].bestGain, bestGain, p[].bestGainOverflow)
      let knownGain = not accepted or finite(gain)
      if finite(wallNs) and wallNs >= 0:
        inc p[].wallSamples
        addFinite(p[].wallNs, wallNs, p[].wallOverflow)
        if knownGain:
          inc p[].wallGainSamples
          if accepted: addFinite(p[].wallSampleGain, gain, p[].wallGainOverflow)
      if finite(cpuNs) and cpuNs >= 0:
        inc p[].cpuSamples
        addFinite(p[].cpuNs, cpuNs, p[].cpuOverflow)
        if knownGain:
          inc p[].cpuGainSamples
          if accepted: addFinite(p[].cpuSampleGain, gain, p[].cpuGainOverflow)

    template profileAnnealingMove*(profile, stage, neighborhood, feasible, accepted,
        newBest, gain, bestGain: untyped; wallNs: untyped = -1.0; cpuNs: untyped = -1.0) =
      observe(profile, stage, neighborhood, feasible, accepted, newBest,
        float(gain), float(bestGain), float(wallNs), float(cpuNs))

    proc saveAnnealingProfile*(profile: AnnealingProfile; path: string) =
      var rows = newJArray()
      for stage in 0..<profile.stages:
        for i, name in profile.names:
          rows.add %*{"stage": stage, "name": name, "counts": profile.cells[stage * profile.names.len + i]}
      writeFile(path, $(%*{"schema": 1, "stages": profile.stages, "rows": rows}))

    template profileAnnealingFile*(profile, names, stages, path, body: untyped) =
      block:
        var profile = initAnnealingProfile(names, stages)
        try:
          body
        finally:
          profile.saveAnnealingProfile(path)
  else:
    template profileAnnealingMove*(profile, stage, neighborhood, feasible, accepted,
        newBest, gain, bestGain: untyped; wallNs: untyped = -1.0; cpuNs: untyped = -1.0) = discard
    template profileAnnealingFile*(profile, names, stages, path, body: untyped) =
      block: body
