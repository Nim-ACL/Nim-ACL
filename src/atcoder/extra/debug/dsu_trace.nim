when not declared(ATCODER_EXTRA_DEBUG_DSU_TRACE_HPP):
  const ATCODER_EXTRA_DEBUG_DSU_TRACE_HPP* = 1
  when defined(naclTraceDS) or defined(naclTraceAll):
    import atcoder/dsu
    import atcoder/extra/debug/execution_trace
    export execution_trace

    proc observeDSU*(trace: var ExecutionTrace, dsu: DSU, phase: string) =
      for i, value in dsu.dsuTraceEntries:
        recordExecution(trace,"dsu/" & phase,"parentOrSize[" & $i & "]","",$value,0,@[])

    template traceDSUOperation*(trace, dsu, label, body: untyped) =
      block:
        recordExecution(trace,"dsu/operation","operation","",label,0,@[])
        observeDSU(trace,dsu,"before")
        try:
          body
        finally:
          observeDSU(trace,dsu,"after")
  else:
    template traceDSUOperation*(trace,dsu,label,body:untyped) = body
