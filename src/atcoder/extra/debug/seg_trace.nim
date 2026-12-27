when not declared(ATCODER_EXTRA_DEBUG_SEG_TRACE_HPP):
  const ATCODER_EXTRA_DEBUG_SEG_TRACE_HPP* = 1
  when defined(naclTraceDS) or defined(naclTraceAll):
    import atcoder/extra/debug/execution_trace
    export execution_trace

    type SegTraceScope = object
      trace: ptr ExecutionTrace
      storage: pointer
      step, parent: int
    var segScope {.threadvar.}: SegTraceScope

    template segScalar(value: untyped): string =
      when typeof(value) is SomeNumber or typeof(value) is bool or typeof(value) is char or typeof(value) is string:
        system.`$`(value)
      else:
        "<opaque>"

    template segText*(value: untyped): string =
      when typeof(value) is tuple:
        block:
          var text = "("
          for name, field in fieldPairs(value):
            if text.len > 1: text.add ", "
            text.add name & "=" & segScalar(field)
          text.add ")"
          text
      else:
        segScalar(value)

    proc segLog(): ptr ExecutionTrace = segScope.trace
    proc segParent(): int = segScope.parent
    proc segActive(storage: pointer): bool =
      segScope.trace != nil and segScope.storage != nil and
        segScope.storage == storage and segScope.parent > 0

    proc beginSegOperation(storage: pointer, size, n: int, name: string): int =
      result = segScope.parent
      segScope.parent = 0
      if segScope.trace != nil and segScope.storage != nil and segScope.storage == storage:
        let step = segScope.step
        inc segScope.step
        segScope.parent = segScope.trace[].appendEvent("ds/operation", "operation[" & $step & "]",
          $size & ":" & $n, name)

    proc endSegOperation(previous: int) =
      segScope.parent = previous

    template segOperation*(tree, name: untyped) =
      let previousSegOperation = beginSegOperation(segTraceStorage(tree), tree.size, tree.len, name)
      defer:
        endSegOperation(previousSegOperation)

    proc segBoundaryResult(): bool =
      segLog()[].events[segParent()-1].after in ["max_right","min_left"]

    template segObserve*(tree, kind, key, before, after: untyped) =
      if segActive(segTraceStorage(tree)):
        if segLog()[].events.len < segLog()[].limit:
          let observedKind = kind
          let hint = if observedKind == "ds/target": "text"
                     elif observedKind == "ds/result" and segBoundaryResult(): "text"
                     else:
                       when compiles(traceNumberHint(typeof(tree).S)):
                         traceNumberHint(typeof(tree).S)
                       else: ""
          recordExecution(segLog()[], observedKind, key, before, after, segParent(), @[], hint)
        else:
          inc segLog()[].omitted
          segLog()[].limitReached = true

    template segWrite*(tree, index, kind, body: untyped) =
      block:
        let observing = segActive(segTraceStorage(tree)) and segLog()[].events.len < segLog()[].limit
        var previous: string
        if observing: previous = segText(tree.d[index])
        body
        if observing:
          segObserve(tree, kind, "node[" & $index & "]", previous, segText(tree.d[index]))
        elif segActive(segTraceStorage(tree)):
          inc segLog()[].omitted
          segLog()[].limitReached = true

    proc enterSegTrace(trace: var ExecutionTrace, storage: pointer): SegTraceScope =
      result = segScope
      segScope = SegTraceScope(trace: addr trace, storage: storage)

    proc leaveSegTrace(previous: SegTraceScope) =
      segScope = previous

    template traceSeg*(log, tree, body: untyped) =
      block:
        mixin segTraceStorage, snapshotSegTrace
        let previous = enterSegTrace(log, segTraceStorage(tree))
        try:
          snapshotSegTrace(tree, log)
          body
        finally:
          leaveSegTrace(previous)

    template traceSegFile*(tree, path, body: untyped) =
      block:
        var fileLog = initExecutionTrace(4000)
        try:
          traceSeg(fileLog, tree):
            body
        finally:
          fileLog.saveExecution(path)

    template traceSegFile*(tree, body: untyped) =
      traceSegFile(tree, "seg.trace.json", body)
  else:
    template segOperation*(tree, name: untyped) = discard
    template segObserve*(tree, kind, key, before, after: untyped) = discard
    template segWrite*(tree, index, kind, body: untyped) = body
    template traceSeg*(log, tree, body: untyped) =
      block: body
    template traceSegFile*(tree, path, body: untyped) =
      block: body
    template traceSegFile*(tree, body: untyped) =
      block: body
