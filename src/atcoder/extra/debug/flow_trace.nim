when not declared(ATCODER_EXTRA_DEBUG_FLOW_TRACE_HPP):
  const ATCODER_EXTRA_DEBUG_FLOW_TRACE_HPP* = 1
  when defined(naclTraceGraph) or defined(naclTraceAll):
    import atcoder/extra/debug/execution_trace
    export execution_trace
    type FlowTraceScope = object
      trace: ptr ExecutionTrace
      target: pointer
      active: bool
    var currentFlowTrace {.threadvar.}: FlowTraceScope
    template flowText*(value:untyped):string =
      when value is SomeNumber or value is seq[bool]:
        $value
      else:
        "<opaque>"
    proc flowRecording*():bool = currentFlowTrace.active
    proc flowTraceLog():ptr ExecutionTrace = currentFlowTrace.trace
    template flowObserve*(kind,key,before,after:untyped) =
      if flowRecording():
        recordExecution(flowTraceLog()[],kind,key,before,after,0,@[])
    proc flowPathText*(reverseEdges:openArray[string]):string =
      for i in countdown(reverseEdges.high,0):
        if result.len>0: result.add " "
        result.add reverseEdges[i]
    proc beginFlow(target:pointer,s,t:int):bool =
      result=currentFlowTrace.active
      currentFlowTrace.active=currentFlowTrace.trace!=nil and currentFlowTrace.target==target
      if currentFlowTrace.active:
        flowObserve("flow/start","source/sink","",$s & ":" & $t)
    proc endFlow(previous:bool) =
      currentFlowTrace.active=previous
    template flowOperation*(g,s,t:untyped) =
      let previousFlowActive=beginFlow(cast[pointer](addr g),s,t)
      defer:
        endFlow(previousFlowActive)
    proc enterFlowTrace(log:var ExecutionTrace,target:pointer):FlowTraceScope =
      result=currentFlowTrace
      currentFlowTrace=FlowTraceScope(trace:addr log,target:target)
    proc leaveFlowTrace(previous:FlowTraceScope) =
      currentFlowTrace=previous
    template traceFlow*(log,g,body:untyped) =
      block:
        let previous=enterFlowTrace(log,cast[pointer](addr g))
        try:
          body
        finally:
          leaveFlowTrace(previous)
    template traceFlowFile*(g,path,body:untyped) =
      block:
        var fileLog=initExecutionTrace(4000)
        try:
          traceFlow(fileLog,g):
            body
        finally:
          fileLog.saveExecution(path)
    template traceFlowFile*(g,body:untyped) =
      traceFlowFile(g,"flow.trace.json",body)
    template traceFlowCut*(cut:untyped) =
      if flowTraceLog()!=nil:
        recordExecution(flowTraceLog()[],"flow/cut","cut","",flowText(cut),0,@[])
  else:
    template flowOperation*(g,s,t:untyped) = discard
    template flowObserve*(kind,key,before,after:untyped) = discard
    template traceFlow*(log,g,body:untyped) =
      block: body
    template traceFlowFile*(g,path,body:untyped) =
      block: body
    template traceFlowFile*(g,body:untyped) =
      block: body
    template traceFlowCut*(cut:untyped) = discard
