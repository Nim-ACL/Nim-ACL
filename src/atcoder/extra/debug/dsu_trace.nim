when not declared(ATCODER_EXTRA_DEBUG_DSU_TRACE_HPP):
  const ATCODER_EXTRA_DEBUG_DSU_TRACE_HPP* = 1
  when defined(naclTraceDS) or defined(naclTraceAll):
    import atcoder/dsu
    import atcoder/extra/debug/execution_trace
    export execution_trace

    proc observeDSU*(trace: var ExecutionTrace, dsu: DSU, phase: string) =
      var count = 0
      for i, value in dsu.dsuTraceEntries:
        recordExecution(trace,"dsu/" & phase,"parentOrSize[" & $i & "]","",$value,0,@[])
        inc count
      recordExecution(trace,"dsu/snapshot-end","snapshot",phase,$count,0,@[])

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

    template traceDSUOperation*(trace, dsu, label, body: untyped) =
      block:
        recordExecution(trace,"dsu/operation","operation","",label,0,@[])
        observeDSU(trace,dsu,"before")
        try:
          body
        finally:
          observeDSU(trace,dsu,"after")
  else:
    template checkpointDSU*(trace,dsu,step:untyped) = discard
    template traceDSUOperation*(trace,dsu,label,body:untyped) =
      block:
        body
