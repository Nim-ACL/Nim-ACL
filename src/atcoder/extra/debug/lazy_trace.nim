when not declared(ATCODER_EXTRA_DEBUG_LAZY_TRACE_HPP):
  const ATCODER_EXTRA_DEBUG_LAZY_TRACE_HPP* = 1

  when defined(naclTraceDS) or defined(naclTraceAll):
    import std/macros
    import atcoder/lazysegtree
    import atcoder/extra/debug/execution_trace

    macro traceLazyOperation*(trace, tree, step, maxNodes, body: untyped): untyped =
      ## Use an identifier for tree and trace. The body is one operation
      ## statement; no return/break or escaping declarations. Observations
      ## require pure value formatting and stable storage for this statement.
      if trace.kind notin {nnkIdent, nnkSym} or tree.kind notin {nnkIdent, nnkSym}:
        error("traceLazyOperation expects trace and tree variable identifiers")
      let source = newLit(body.lineInfo)
      let statement = newLit(body.repr)
      result = quote do:
        block:
          let observing = `trace`.events.len < `trace`.limit
          var observedStep, observedNodes: int
          var before: seq[LazyObservation]
          if observing:
            observedStep = `step`
            observedNodes = `maxNodes`
            doAssert observedNodes >= 0 and observedNodes < int.high
            before = lazyTraceSnapshot(`tree`, observedNodes)
          var operation = -1
          if observing:
            operation = `trace`.appendEvent("ds/operation", "operation[" & $observedStep & "]",
              $`tree`.size & ":" & $`tree`.len, `statement`, source = `source`)
            if operation == 1:
              for observation in before:
                discard `trace`.appendEvent("ds/snapshot", observation.key,
                  "", observation.value, parent = operation, source = `source`)
          else:
            inc `trace`.omitted
            `trace`.limitReached = true
          let previous = enterLazyTrace(`trace`, `tree`, operation, observedNodes)
          try:
            `body`
          finally:
            leaveLazyTrace(previous)
          if observing:
            recordLazyOperation(`trace`, `tree`, operation, before,
              observedNodes, `source`)

    proc checkpointOperation*[T](trace: var ExecutionTrace, step: int,
                                 key: string, value: T,
                                 source = "") =
      ## Compare already computed results, not an extra tree query.
      if trace.checkpoints.len >= trace.limit:
        inc trace.omittedCheckpoints
        return
      let display = $value
      let physical = "result[" & $step & "][" & key & "]"
      var parent = 0
      for i in countdown(trace.events.high, 0):
        if trace.events[i].key == "operation[" & $step & "]":
          parent = trace.events[i].id
          break
      let event = trace.appendEvent("ds/result", physical, "", display,
        parent = parent, source = source)
      trace.checkpoints.add ExecutionCheckpoint(step: step, key: key,
        event: trace.events.len, value: display, physicalKey: physical,
        sourceVersion: event)

    template traceLazyFile*(tree, path, body: untyped) =
      block:
        var fileLog = initExecutionTrace(4000)
        let previous = enterLazyFile(fileLog,tree,64)
        try:
          body
        finally:
          leaveLazyFile(previous)
          fileLog.saveExecution(path)

    template traceLazyFile*(tree, body: untyped) =
      traceLazyFile(tree,"lazy.trace.json",body)

  else:
    template traceLazyFile*(tree,path,body:untyped) =
      block:
        body
    template traceLazyFile*(tree,body:untyped) =
      block:
        body
    template traceLazyOperation*(trace, tree, step, maxNodes, body: untyped): untyped = body
    template checkpointOperation*(trace, step, key, value: untyped, source: untyped = "") = discard
