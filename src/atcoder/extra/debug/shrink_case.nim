when not declared(ATCODER_EXTRA_DEBUG_SHRINK_CASE_HPP):
  const ATCODER_EXTRA_DEBUG_SHRINK_CASE_HPP* = 1

  import std/[monotimes, times]
  import atcoder/extra/debug/stress_test

  type ShrinkResult*[T] = object
    value*: T
    attempts*, accepted*: int
    elapsedNs*: int64
    budgetExhausted*: bool

  proc shrinkSeqImpl[T](input: seq[T], fails: proc(input: seq[T]): bool,
      valid: proc(input: seq[T]): bool = nil,
      simpler: proc(value: T): seq[T] = nil,
      maxAttempts = 1000, checkInitial = true): ShrinkResult[seq[T]] =
    ## Invalid inputs are never passed to fails. The initial input must be
    ## valid and failing. Count attempts, including invalid candidates.
    doAssert maxAttempts >= 0
    if checkInitial:
      doAssert valid == nil or valid(input)
      doAssert fails(input)
    let started = getMonoTime()
    result.value = input
    template offer(candidate: seq[T]): bool =
      block:
        inc result.attempts
        let accepted = (valid == nil or valid(candidate)) and fails(candidate)
        if accepted:
          result.value = candidate
          inc result.accepted
        accepted
    while result.attempts < maxAttempts:
      let n = result.value.len
      var chunk = n
      var changed = false
      while chunk > 0 and not changed and result.attempts < maxAttempts:
        var first = 0
        while first < n and result.attempts < maxAttempts:
          let stop = first + min(chunk,n-first)
          var candidate = newSeqOfCap[T](n-(stop-first))
          for j in 0..<first: candidate.add result.value[j]
          for j in stop..<n: candidate.add result.value[j]
          if offer(candidate):
            changed = true
            break
          first = stop
        chunk = chunk div 2
      if changed: continue
      if simpler != nil:
        for i in 0..<n:
          for replacement in simpler(result.value[i]):
            if result.attempts >= maxAttempts: break
            var candidate = newSeq[T](n)
            for j in 0..<n: candidate[j] = result.value[j]
            candidate[i] = replacement
            if offer(candidate):
              changed = true
              break
          if changed or result.attempts >= maxAttempts: break
      if not changed: break
    result.budgetExhausted = result.attempts >= maxAttempts
    result.elapsedNs = (getMonoTime()-started).inNanoseconds

  proc shrinkSeq*[T](input: seq[T], fails: proc(input: seq[T]): bool,
      valid: proc(input: seq[T]): bool = nil,
      simpler: proc(value: T): seq[T] = nil,
      maxAttempts = 1000): ShrinkResult[seq[T]] =
    shrinkSeqImpl(input,fails,valid,simpler,maxAttempts)

  proc smallerInt*(x: int): seq[int] =
    ## Signed magnitudes shrink even for low(int).
    if x == 0: return
    result.add 0
    let step = if x > 0: 1 else: -1
    if x != step: result.add step
    let half = x div 2
    if half != 0 and half != step: result.add half

  proc shrinkString*(input: string, fails: proc(input: string): bool,
      valid: proc(input: string): bool = nil,
      maxAttempts = 1000): ShrinkResult[string] =
    ## Byte deletion. Supply valid to enforce UTF-8 or an input alphabet.
    proc toText(bytes: seq[char]): string =
      result = newString(bytes.len)
      for i,c in bytes: result[i] = c
    var bytes = newSeq[char](input.len)
    for i,c in input: bytes[i] = c
    let selected = shrinkSeq(bytes,
      proc(candidate: seq[char]): bool = fails(toText(candidate)),
      proc(candidate: seq[char]): bool = valid == nil or valid(toText(candidate)),
      maxAttempts = maxAttempts)
    ShrinkResult[string](value: toText(selected.value), attempts: selected.attempts,
      accepted: selected.accepted, budgetExhausted: selected.budgetExhausted,
      elapsedNs: selected.elapsedNs)

  type GraphCase* = tuple[n: int, edges: seq[TestEdge]]

  proc shrinkGraph*(input: GraphCase, fails: proc(input: GraphCase): bool,
      valid: proc(input: GraphCase): bool, maxAttempts = 1000): ShrinkResult[GraphCase] =
    ## Try edge deletion and then vertex deletion with contiguous relabelling.
    ## The validator decides whether the graph must remain a tree, DAG, etc.
    doAssert maxAttempts >= 0 and valid(input) and fails(input)
    let started = getMonoTime()
    result.value = input
    while result.attempts < maxAttempts:
      let n = result.value.n
      let current = result.value.edges
      proc candidateGraph(edges: seq[TestEdge]): GraphCase = (n,edges)
      let edgeTry = shrinkSeqImpl(current,
        proc(edges: seq[TestEdge]): bool = fails(candidateGraph(edges)),
        proc(edges: seq[TestEdge]): bool = valid(candidateGraph(edges)),
        maxAttempts = maxAttempts-result.attempts, checkInitial = false)
      result.value.edges = edgeTry.value
      result.attempts += edgeTry.attempts
      result.accepted += edgeTry.accepted
      var changed = false
      for v in 0..<n:
        if result.attempts >= maxAttempts: break
        var candidate: GraphCase = (n-1,@[])
        for e in result.value.edges:
          if e.src == v or e.dst == v: continue
          candidate.edges.add (e.src-ord(e.src>v), e.dst-ord(e.dst>v))
        inc result.attempts
        if valid(candidate) and fails(candidate):
          result.value = candidate
          inc result.accepted
          changed = true
          break
      if not changed: break
    result.budgetExhausted = result.attempts >= maxAttempts
    result.elapsedNs = (getMonoTime()-started).inNanoseconds
