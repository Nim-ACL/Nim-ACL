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
      elif compiles(tree.parent):
        (if tree.parent.len>0: cast[pointer](unsafeAddr tree.parent[0]) else: nil)
      else:
        (if tree.dep.len>0: cast[pointer](unsafeAddr tree.dep[0]) else: nil)
    template treeScalar(value:untyped):string =
      when value is SomeNumber or value is string or value is bool:
        system.`$`(value)
      else:
        "<opaque>"
    template treeValue*(value:untyped):string =
      when value is tuple:
        block:
          var text="("
          for name, field in fieldPairs(value):
            if text.len>1: text.add ", "
            text.add name & "=" & treeScalar(field)
          text.add ")"
          text
      elif value is array:
        block:
          var text="["
          for i in low(value)..high(value):
            if i!=low(value): text.add ", "
            text.add treeScalar(value[i])
          text.add "]"
          text
      else:
        treeScalar(value)
    proc treeTraceLog():ptr ExecutionTrace = currentTreeTrace.trace
    proc treeRecording(storage:pointer):bool =
      currentTreeTrace.trace!=nil and currentTreeTrace.storage!=nil and storage==currentTreeTrace.storage
    template treeObserve*(tree,kind,key,before,after:untyped) =
      if treeRecording(treeTraceStorage(tree)):
        recordExecution(treeTraceLog()[],kind,key,before,after,0,@[])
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
      if treeTraceLog()!=nil:
        let keyText=logicalKey
        let valueText = $observed
        let event=treeTraceLog()[].appendEvent("tree/checkpoint",keyText,"",valueText)
        if event>0:
          treeTraceLog()[].checkpoints.add ExecutionCheckpoint(step:logicalStep,key:keyText,value:valueText,event:event)
        else:
          inc treeTraceLog()[].omittedCheckpoints
    template traceTreeDiameter*(observed:untyped) =
      if treeTraceLog()!=nil:
        let diameter=observed
        when diameter.len is SomeNumber:
          recordExecution(treeTraceLog()[],"tree/result","diameter","",$diameter.len,0,@[])
        for i,v in diameter.path:
          recordExecution(treeTraceLog()[],"graph/path","diameter[" & $i & "]","",$v,0,@[])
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
    template traceTreeDiameter*(observed:untyped) = discard
    template traceTree*(log,tree,body:untyped) =
      block:
        body
    template traceTreeFile*(tree,path,body:untyped) =
      block:
        body
    template traceTreeFile*(tree,body:untyped) =
      block:
        body
