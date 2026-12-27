when not declared(ATCODER_EXTRA_DEBUG_DSU_TRACE_HPP):
  const ATCODER_EXTRA_DEBUG_DSU_TRACE_HPP* = 1
  when defined(naclTraceDS) or defined(naclTraceAll):
    import atcoder/dsu
    import atcoder/extra/debug/execution_trace
    export execution_trace, observeDSU, checkpointDSU

    template traceDSUOperation*(trace, dsu, label, body: untyped) =
      block:
        recordExecution(trace,"dsu/operation","operation","",label,0,@[])
        observeDSU(trace,dsu,"before")
        try:
          body
        finally:
          observeDSU(trace,dsu,"after")
    template traceDsuFile*(dsu, path, body: untyped) =
      block:
        var fileLog = initExecutionTrace(4000)
        let previous = enterDsuFile(fileLog,dsu)
        try:
          body
        finally:
          leaveDsuFile(previous)
          fileLog.saveExecution(path)

    template traceDsuFile*(dsu,body:untyped) =
      traceDsuFile(dsu,"dsu.trace.json",body)
  else:
    template traceDsuFile*(dsu,path,body:untyped) =
      block:
        body
    template traceDsuFile*(dsu,body:untyped) =
      block:
        body
    template checkpointDSU*(trace,dsu,step:untyped) = discard
    template traceDSUOperation*(trace,dsu,label,body:untyped) =
      block:
        body
