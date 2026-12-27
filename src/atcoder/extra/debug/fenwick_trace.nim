when not declared(ATCODER_EXTRA_DEBUG_FENWICK_TRACE_HPP):
  const ATCODER_EXTRA_DEBUG_FENWICK_TRACE_HPP* = 1
  when defined(naclTraceDS) or defined(naclTraceAll):
    import atcoder/extra/debug/execution_trace
    export execution_trace
    var activeFenwickTrace {.threadvar.}: ptr ExecutionTrace

    template fenwickText(value: untyped): string =
      when typeof(value) is SomeNumber: $value
      else: "<opaque>"

    template fenwickObserve*(kind,key,before,after: untyped) =
      if activeFenwickTrace != nil:
        recordExecution(activeFenwickTrace[],kind,key,before,after,0,@[])

    template fenwickRangeResult*(l,r,value:untyped) =
      fenwickObserve("fenwick/range-result","range[" & $l & "][" & $r & "]","",fenwickText(value))

    template fenwickRead*(index,cell:untyped) =
      fenwickObserve("fenwick/read","cell[" & $index & "]","",fenwickText(cell))

    template fenwickStep*(kind,key,cell,body: untyped) =
      block:
        let trace = activeFenwickTrace
        let recording = trace != nil and trace[].events.len < trace[].limit
        var previous: string
        if recording:
          previous = fenwickText(cell)
        body
        if trace != nil:
          if recording:
            recordExecution(trace[],kind,key,previous,fenwickText(cell),0,@[])
          else:
            inc trace[].omitted
            trace[].limitReached = true

    template traceFenwickOperation*(trace,label,body: untyped) =
      block:
        let previous = activeFenwickTrace
        activeFenwickTrace = addr trace
        try:
          fenwickObserve("fenwick/operation","operation","",label)
          body
        finally:
          activeFenwickTrace = previous

    template observeFenwickCells(trace, tree, count: untyped) =
      for i in 0..<count:
        recordExecution(trace,"fenwick/snapshot","cell[" & $(i+1) & "]","",fenwickText(tree.data[i]),0,@[])

    template observeFenwick*(trace, tree: untyped) =
      observeFenwickCells(trace,tree,tree.len)

    type FenwickFileScope = object
      trace: ptr ExecutionTrace
      storage: pointer
      next: int
    var fenwickFileScope {.threadvar.}: FenwickFileScope

    template fenwickStorage(tree: untyped): pointer =
      (if tree.data.len > 0: cast[pointer](unsafeAddr tree.data[0]) else: nil)

    proc beginFenwickFile(storage:pointer,name:string):bool =
      let fileTrace = fenwickFileScope.trace
      result = fileTrace != nil and activeFenwickTrace == nil and
        fenwickFileScope.storage != nil and fenwickFileScope.storage == storage
      if result:
        activeFenwickTrace = fileTrace
        let step = fenwickFileScope.next
        inc fenwickFileScope.next
        fenwickObserve("fenwick/operation","operation[" & $step & "]","",name)

    proc endFenwickFile() =
      activeFenwickTrace = nil

    proc enterFenwickFile(trace:var ExecutionTrace,storage:pointer):FenwickFileScope =
      result = fenwickFileScope
      fenwickFileScope = FenwickFileScope(trace:addr trace,storage:storage)

    proc leaveFenwickFile(previous:FenwickFileScope) =
      fenwickFileScope = previous

    template fenwickFileOperation*(tree,name:untyped) =
      let fileActive = beginFenwickFile(fenwickStorage(tree),name)
      defer:
        if fileActive: endFenwickFile()

    template traceFenwickFile*(tree,path,body:untyped) =
      block:
        var fileLog = initExecutionTrace(4000)
        let selectedTree = addr tree
        let previous = enterFenwickFile(fileLog,fenwickStorage(selectedTree[]))
        let cells = min(selectedTree[].len,min(1000,fileLog.limit div 4))
        observeFenwickCells(fileLog,selectedTree[],cells)
        if cells < selectedTree[].len:
          fileLog.omitted += selectedTree[].len-cells
          recordExecution(fileLog,"fenwick/partial-snapshot","snapshot","",$cells & "/" & $selectedTree[].len,0,@[])
        try:
          body
        finally:
          leaveFenwickFile(previous)
          fileLog.saveExecution(path)

    template traceFenwickFile*(tree,body:untyped) =
      traceFenwickFile(tree,"fenwick.trace.json",body)

    proc checkpointFenwick*[T](trace:var ExecutionTrace, step:int, key:string, value:T) =
      when T isnot SomeNumber and T isnot string:
        inc trace.omittedCheckpoints
      else:
        if trace.checkpoints.len >= trace.limit:
          inc trace.omittedCheckpoints
        else:
          let text = $value
          let id = trace.appendEvent("fenwick/result",key,"",text)
          trace.checkpoints.add ExecutionCheckpoint(step:step,event:trace.events.len,key:key,
            value:text,physicalKey:key,sourceVersion:id)
  else:
    template fenwickFileOperation*(tree,name:untyped) = discard
    template traceFenwickFile*(tree,path,body:untyped) =
      block:
        body
    template traceFenwickFile*(tree,body:untyped) =
      block:
        body
    template fenwickRangeResult*(l,r,value:untyped) = discard
    template fenwickRead*(index,cell:untyped) = discard
    template fenwickObserve*(kind,key,before,after:untyped) = discard
    template fenwickStep*(kind,key,cell,body:untyped) = body
    template traceFenwickOperation*(trace,label,body:untyped) =
      block:
        body
    template observeFenwick*(trace,tree:untyped) = discard
    template checkpointFenwick*(trace,step,key,value:untyped) = discard
