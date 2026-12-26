when not declared(ATCODER_EXTRA_DEBUG_LAZY_TRACE_HPP):
  const ATCODER_EXTRA_DEBUG_LAZY_TRACE_HPP* = 1

  when defined(naclTraceDS) or defined(naclTraceAll):
    import std/macros
    import atcoder/lazysegtree
    import atcoder/extra/debug/execution_trace

    type LazyObservation = tuple[key, value: string]

    proc snapshot[ST: LazySegTree](tree: ST, maxNodes: int): seq[LazyObservation] =
      # Observe the existing storage only. get/prod would push lazy tags.
      for i in 1..<min(2 * tree.size, min(tree.d.len, maxNodes + 1)):
        result.add ("node[" & $i & "]", $tree.d[i])
      for i in 1..<min(tree.size, min(tree.lz.len, maxNodes + 1)):
        result.add ("lazy[" & $i & "]", $tree.lz[i])

    proc recordLazyOperation[ST: LazySegTree](trace: var ExecutionTrace,
        tree: ST, operation: int, before: seq[LazyObservation], maxNodes: int,
        source: string) =
      if operation < 0: return
      let after = snapshot(tree, maxNodes)
      # A reinitialized tree may have a different shape. No inferred node
      # correspondence beyond the existing physical index.
      for i, observed in after:
        var previous = "unobserved"
        if i < before.len and before[i].key == observed.key:
          previous = before[i].value
        else:
          for old in before:
            if old.key == observed.key:
              previous = old.value
              break
        discard trace.appendEvent("ds/snapshot", observed.key, previous,
          observed.value, parent = operation, source = source)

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
            before = snapshot(`tree`, observedNodes)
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

  else:
    template traceLazyOperation*(trace, tree, step, maxNodes, body: untyped): untyped = body
    template checkpointOperation*(trace, step, key, value: untyped, source: untyped = "") = discard
