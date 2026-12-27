when not declared(ATCODER_EXTRA_DEBUG_INPUT_SHRINK_HPP):
  const ATCODER_EXTRA_DEBUG_INPUT_SHRINK_HPP* = 1
  import std/[monotimes, times]
  import atcoder/extra/debug/shrink_case
  export shrink_case

  proc smallerCases*[T](value: T, limit = 1000): seq[T] =
    ## Bounded structural candidates. A problem-specific validator is required
    ## when deletion or value changes can break input constraints.
    when T is int:
      for x in smallerInt(value):
        if result.len >= limit: break
        result.add x
    elif T is string or T is seq:
      var chunk = value.len
      while chunk > 0 and result.len < limit:
        var start = 0
        while start < value.len and result.len < limit:
          let stop = start + min(chunk, value.len - start)
          result.add value[0..<start] & value[stop..<value.len]
          start = stop
        chunk = chunk div 2
      when T is seq:
        for i in 0..<value.len:
          if result.len >= limit: break
          for replacement in smallerCases(value[i], limit - result.len):
            var candidate = value
            candidate[i] = replacement
            result.add candidate
    elif T is tuple:
      var candidate = value
      for name, field, original in fieldPairs(candidate, value):
        if result.len < limit:
          for replacement in smallerCases(original, limit - result.len):
            field = replacement
            result.add candidate
          field = original

  proc shrinkInput*[I](input: I, fails: proc(input: I): bool,
      valid: proc(input: I): bool = nil,
      simpler: proc(input: I): seq[I] = nil,
      maxAttempts = 1000): ShrinkResult[I] =
    doAssert maxAttempts >= 0
    doAssert valid == nil or valid(input)
    let started = getMonoTime()
    result.value = input
    while result.attempts < maxAttempts:
      let candidates = if simpler == nil:
        smallerCases(result.value, maxAttempts - result.attempts)
      else: simpler(result.value)
      var changed = false
      for candidate in candidates:
        if result.attempts >= maxAttempts: break
        inc result.attempts
        if (valid == nil or valid(candidate)) and fails(candidate):
          result.value = candidate
          inc result.accepted
          changed = true
          break
      if not changed: break
    result.budgetExhausted = result.attempts >= maxAttempts
    result.elapsedNs = (getMonoTime() - started).inNanoseconds

