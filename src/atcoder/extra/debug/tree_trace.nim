when not declared(ATCODER_EXTRA_DEBUG_TREE_TRACE_HPP):
  const ATCODER_EXTRA_DEBUG_TREE_TRACE_HPP* = 1
  when defined(naclTraceGraph) or defined(naclTraceAll):
    import atcoder/extra/debug/execution_trace
    export execution_trace
    type TreeTraceScope = object
      trace: ptr ExecutionTrace
      storage: pointer
    var currentTreeTrace {.threadvar.}: TreeTraceScope
    template treeTraceStorage(tree:untyped):pointer =
      when compiles(tree.par):
        (if tree.par.len>0: cast[pointer](unsafeAddr tree.par[0]) else: nil)
      else:
        (if tree.dep.len>0: cast[pointer](unsafeAddr tree.dep[0]) else: nil)
    template treeObserve*(tree,kind,key,before,after:untyped) =
      if currentTreeTrace.trace != nil and currentTreeTrace.storage != nil and
          treeTraceStorage(tree)==currentTreeTrace.storage:
        recordExecution(currentTreeTrace.trace[],kind,key,before,after,0,@[])
    proc enterTreeTrace(trace:var ExecutionTrace,storage:pointer):TreeTraceScope =
      result=currentTreeTrace
      currentTreeTrace=TreeTraceScope(trace:addr trace,storage:storage)
    proc leaveTreeTrace(previous:TreeTraceScope) =
      currentTreeTrace=previous
    template traceTree*(log,tree,body:untyped) =
      block:
        mixin snapshotTreeTrace
        let previous=enterTreeTrace(log,treeTraceStorage(tree))
        try:
          snapshotTreeTrace(tree,log)
          body
        finally:
          leaveTreeTrace(previous)
    template traceTreeCheckpoint*(logicalStep,logicalKey,observed:untyped) =
      if currentTreeTrace.trace!=nil:
        let keyText=logicalKey
        let valueText = $observed
        let event=currentTreeTrace.trace[].appendEvent("tree/checkpoint",keyText,"",valueText)
        if event>0:
          currentTreeTrace.trace[].checkpoints.add ExecutionCheckpoint(step:logicalStep,key:keyText,value:valueText,event:event)
        else:
          inc currentTreeTrace.trace[].omittedCheckpoints
    template traceTreeFile*(tree,path,body:untyped) =
      block:
        var fileLog=initExecutionTrace(4000)
        try:
          traceTree(fileLog,tree):
            body
        finally:
          fileLog.saveExecution(path)
    template traceTreeFile*(tree,body:untyped) =
      traceTreeFile(tree,"tree.trace.json",body)
  else:
    template treeObserve*(tree,kind,key,before,after:untyped) = discard
    template traceTreeCheckpoint*(logicalStep,logicalKey,observed:untyped) = discard
    template traceTree*(log,tree,body:untyped) =
      block:
        body
    template traceTreeFile*(tree,path,body:untyped) =
      block:
        body
    template traceTreeFile*(tree,body:untyped) =
      block:
        body
