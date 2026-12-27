when not declared ATCODER_DSU_HPP:
  const ATCODER_DSU_HPP* = 1

  import std/sequtils

  type
    DSU* = ref object
      n: int
      par_or_siz: seq[int]

  when defined(naclTraceDS) or defined(naclTraceAll):
    import atcoder/extra/debug/execution_trace

    iterator dsuTraceEntries*(self: DSU): tuple[index,value:int] =
      ## Read the physical parent/size entries without path compression.
      for i, value in self.par_or_siz:
        yield (i,value)
    proc observeDSU*(trace: var ExecutionTrace, dsu: DSU, phase: string, maxEntries = int.high) =
      let count = dsu.par_or_siz.len
      let recorded = min(count,min(maxEntries,trace.limit-trace.events.len))
      for i in 0..<recorded:
        recordExecution(trace,"dsu/" & phase,"parentOrSize[" & $i & "]","",$dsu.par_or_siz[i],0,@[])
      if recorded == count:
        recordExecution(trace,"dsu/snapshot-end","snapshot",phase,$count,0,@[])
      else:
        trace.omitted += count-recorded
        recordExecution(trace,"dsu/partial-snapshot","snapshot",phase,$recorded & "/" & $count,0,@[])

    proc checkpointDSU*(trace: var ExecutionTrace, dsu: DSU, step: int) =
      ## Canonical component labels, independent of representative and tree shape.
      var parents: seq[int]
      for _, value in dsu.dsuTraceEntries: parents.add value
      var roots = newSeq[int](parents.len)
      var minimum = newSeq[int](parents.len)
      for i in 0..<parents.len: minimum[i] = parents.len
      for i in 0..<parents.len:
        var r = i
        while parents[r] >= 0: r = parents[r]
        roots[i] = r
        minimum[r] = min(minimum[r],i)
      for i, r in roots:
        if trace.checkpoints.len >= trace.limit:
          inc trace.omittedCheckpoints
        else:
          trace.checkpoints.add ExecutionCheckpoint(step:step,event:trace.events.len,
            key:"component[" & $i & "]",value: $minimum[r],sourceVersion: -1)


    type DsuFileScope* = object
      trace: ptr ExecutionTrace
      target: DSU
      next: int
      busy: bool
    var dsuFileScope {.threadvar.}: DsuFileScope

    proc enterDsuFile*(trace: var ExecutionTrace, self: DSU): DsuFileScope =
      result = dsuFileScope
      dsuFileScope = DsuFileScope(trace: addr trace,target:self)

    proc leaveDsuFile*(previous: DsuFileScope) =
      dsuFileScope = previous

    template dsuFileOperation(self, name: untyped) =
      let fileTrace = dsuFileScope.trace
      let dsuAutoActive {.inject.} = fileTrace != nil and not dsuFileScope.busy and
        dsuFileScope.target == self
      var fileStep = 0
      var fileObserved = false
      if dsuAutoActive:
        dsuFileScope.busy = true
        fileStep = dsuFileScope.next
        inc dsuFileScope.next
        fileObserved = fileTrace[].events.len < fileTrace[].limit
        if fileObserved:
          recordExecution(fileTrace[],"dsu/operation","operation[" & $fileStep & "]","",name,0,@[])
          observeDSU(fileTrace[],self,"before",64)
        else:
          inc fileTrace[].omitted
          fileTrace[].limitReached = true
      defer:
        if dsuAutoActive:
          dsuFileScope.busy = false
          if fileObserved:
            observeDSU(fileTrace[],self,"after",64)
            if self.n <= fileTrace[].limit-fileTrace[].checkpoints.len:
              checkpointDSU(fileTrace[],self,fileStep)
            else:
              fileTrace[].omittedCheckpoints += self.n
    template dsuFileResult(value: untyped) =
      if dsuAutoActive:
        recordExecution(dsuFileScope.trace[],"dsu/result","queryResult","",$value,0,@[])
  else:
    template dsuFileResult(value:untyped) = discard
    template dsuFileOperation(self,name:untyped) = discard

  proc initDSU*(n: int): DSU {.inline.} =
    return DSU(n: n, par_or_siz: newSeqWith(n, -1))

  proc leader*(self: DSU; a: int): int {.inline.} =
    dsuFileOperation(self,"leader")
    ## Path compression
    if self.par_or_siz[a] < 0:
      dsuFileResult(a)
      return a
    self.par_or_siz[a] = self.leader(self.par_or_siz[a])
    dsuFileResult(self.par_or_siz[a])
    return self.par_or_siz[a]

  proc same*(self: DSU; a, b: int): bool {.inline.} =
    dsuFileOperation(self,"same")
    result = self.leader(a) == self.leader(b)
    dsuFileResult(result)

  proc size*(self: DSU; a: int): int {.inline.} =
    dsuFileOperation(self,"size")
    result = - self.par_or_siz[self.leader(a)]
    dsuFileResult(result)

  proc merge*(self: DSU; a, b: int): int {.inline, discardable.} =
    dsuFileOperation(self,"merge")

    var
      x = self.leader(a)
      y = self.leader(b)

    if x == y:
      dsuFileResult(x)
      return x
    if self.par_or_siz[x] > self.par_or_siz[y]: swap(x, y)
    self.par_or_siz[x] += self.par_or_siz[y]
    self.par_or_siz[y] = x
    dsuFileResult(x)
    return x

  proc groups*(self: DSU): seq[seq[int]] {.inline.} =
    dsuFileOperation(self,"groups")
    var
      leaderBuf = newSeq[int](self.n)
      groupsize = newSeq[int](self.n)
    for i in 0 ..< self.n:
      leaderBuf[i] = self.leader(i)
      groupsize[leaderBuf[i]].inc
    result = (0 ..< self.n).mapIt(newSeqOfCap[int](groupsize[it]))
    for i, ldr in leaderBuf:
      result[ldr].add i
    result.keepItIf(it.len > 0)
